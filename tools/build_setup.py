#!/usr/bin/env python3
"""Build SETUP.EXE v1.0 from src/setup and compare its checksum with the original's.

  python3 tools/build_setup.py

The result is build/setup-v1.0/SETUP.EXE, with the linker's SETUP.MAP. Only
the sources, the files in src/setup/link and the Borland tools are read; no
original game file is needed.

A source file here can hold the code of several original ones. modules.json
says which functions and variables belong to which compilation, and this tool
writes one C file for each into the work folder:
  link/modules.json   the 69 compilations: sources with their DOS names,
                      selected functions and variables, command, object
  link/ORDER.ASM      order of the code segments
  link/LINK.RSP       link order of all objects
  link/runtime.json   the members of CL.LIB, which are linked one by one
"""
import json
import re
import shutil
import struct
import time

import borland

SETUP = borland.ROOT / 'src/setup'
LINK = SETUP / 'link'
CYCLES = 'fixed 100000'


def mask(text):
    """The text with comments and literals blanked, every character still at its place."""
    return re.sub(r'/\*[\s\S]*?\*/|//[^\n]*|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'',
                  lambda match: re.sub(r'[^\n]', ' ', match[0]), text)


def functions(text):
    """(what stands before the first function, {name: definition})."""
    blank = mask(text)
    pattern = re.compile(r'^([A-Za-z_][^;{}]*?\b(setup_[A-Za-z0-9_]+)\s*\([^;{}]*\)\s*)\{', re.M)
    found, preamble, end = {}, None, None
    for match in pattern.finditer(blank):
        if end is not None and match.start() < end:
            continue
        if preamble is None:
            preamble = text[:match.start()]
        elif blank[end:match.start()].strip():
            raise ValueError('code between the functions: only definitions may stand there')
        depth, at = 1, match.end()
        while depth and at < len(blank):
            depth += (blank[at] == '{') - (blank[at] == '}')
            at += 1
        if depth or match[2] in found:
            raise ValueError('unbalanced or duplicate function ' + match[2])
        found[match[2]] = text[match.start():at]
        end = at
    return preamble, found


def definitions(text):
    """(preamble, {name: definition}) of the functions and variables of a file."""
    blank = mask(text)
    pattern = re.compile(r'^(?!extern\b)[A-Za-z_][^;{}()\n]*?\b'
                         r'(setup_[A-Za-z0-9_]+)\s*(?:\[[^\]\n]*\]\s*)*(?:=|;)', re.M)
    variables, rest = {}, list(text)
    for match in pattern.finditer(blank):
        if blank[:match.start()].count('{') != blank[:match.start()].count('}'):
            continue
        depth, at = 0, match.start()
        while at < len(blank):
            depth += (blank[at] == '{') - (blank[at] == '}')
            at += 1
            if blank[at - 1] == ';' and not depth:
                break
        else:
            raise ValueError('unterminated variable ' + match[1])
        if match[1] in variables:
            raise ValueError('duplicate variable ' + match[1])
        variables[match[1]] = text[match.start():at]
        for index in range(match.start(), at):
            if rest[index] != '\n':
                rest[index] = ' '
    rest = ''.join(rest)
    if re.search(r'\bsetup_\w+\s*\([^;{}]*\)\s*\{', mask(rest)):
        preamble, code = functions(rest)
    else:
        preamble, code = rest, {}
    return preamble, {**code, **variables}


def selections(module):
    """{source file: names of the definitions this compilation takes from it}."""
    chosen = {}
    for field in ('c_functions', 'c_variables'):
        for name, names in module.get(field, {}).items():
            chosen.setdefault(name, []).extend(names)
    return chosen


def split_sources(modules):
    """The files that are compiled in parts. Every definition must belong to exactly one compilation."""
    parts, owned = {}, {}
    for module in modules:
        for name, names in selections(module).items():
            if name not in parts:
                parts[name] = definitions((SETUP / name).read_text())
            owned.setdefault(name, []).extend(names)
    for name, names in owned.items():
        if sorted(names) != sorted(parts[name][1]):
            odd = set(names) ^ set(parts[name][1]) or {n for n in names if names.count(n) > 1}
            raise SystemExit('%s: not owned by exactly one compilation of modules.json: %s' % (name, ' '.join(sorted(odd))))
    return parts


def stage(module, parts, work):
    """Write the sources of one compilation under their DOS names."""
    folder = work / module['build_directory']
    folder.mkdir()
    short = {(SETUP / name).resolve(): dos for name, dos in module['sources'].items()}
    chosen = selections(module)
    for name, dos in module['sources'].items():
        path = SETUP / name
        if name in chosen:
            preamble, found = parts[name]
            text = preamble + '\n\n'.join(found[n] for n in chosen[name]) + '\n'
        else:
            text = path.read_text()

        def include(match):
            target = (path.parent / match[2]).resolve()
            if target not in short:
                raise SystemExit('modules.json: %s needs %s' % (module['name'], match[2]))
            return match[1] + short[target] + match[3]

        (folder / dos).write_text(re.sub(r'(#\s*include\s*")([^"\n]+)(")', include, text))


def library_members(data):
    """[(name, object)] of an OMF library, in the order they lie in it."""
    at, page, start, members = 0, None, None, []
    while at + 3 <= len(data) and data[at] != 0xf1:
        kind, length = struct.unpack_from('<BH', data, at)
        if kind == 0xf0:
            page = length + 3
        elif kind == 0x80:
            start = at
            name = data[at + 4:at + 4 + data[at + 3]].decode('ascii')
        at += length + 3
        if kind in (0x8a, 0x8b):
            members.append((name, data[start:at]))
            at = (at + page - 1) // page * page
    return members


def trailing_nops(path):
    """Give the calls inside a file that bcc wrote as assembly their original form.

    The original has PUSH CS / near CALL / NOP. TLINK, which shortens far calls
    by itself, would put the NOP in front.
    """
    text = path.read_text()
    publics = set(re.findall(r'^\s*public\s+([_A-Za-z][_A-Za-z0-9]*)\s*$', text, re.M | re.I))

    def local(match):
        indent, name = match[1], match[2]
        if name not in publics:
            return match[0]
        return '%spush cs\n%scall near ptr %s\n%snop' % (indent, indent, name, indent)

    text = re.sub(r'^([ \t]*)call\s+far ptr\s+([_A-Za-z][_A-Za-z0-9]*)[ \t]*$', local, text, flags=re.M | re.I)
    path.write_text('nosmart\n' + text)


def run(work, args, batch, lines, results):
    """Run commands that stop at the first error. bcc can fail without reporting it, so the results are looked for."""
    done = work / 'DONE.TXT'
    done.unlink(missing_ok=True)
    checked = [part for line in lines for part in ((line,) if line.startswith('cd ') else (line, 'if errorlevel 1 goto end'))]
    borland.run_dos(work, args.toolchain, args.dosbox, batch, checked + ['echo ok > DONE.TXT', ':end'], CYCLES)
    missing = [name for name in results if not (work / name).is_file()]
    if missing or not done.is_file():
        raise SystemExit('%s failed: %s\nThe messages are in the .TXT files.' % (
            batch, 'not made: ' + ' '.join(missing) if missing else 'a command reported an error'))


def main():
    args = borland.arguments(__doc__).parse_args()
    args.toolchain = borland.check_toolchain(args.toolchain)
    modules = json.loads((LINK / 'modules.json').read_text())['modules']
    expected = borland.sums(borland.CHECKSUMS)['setup-v1.0/SETUP.EXE']
    parts = split_sources(modules)
    with borland.Work(args.work) as work:
        started = time.time()
        for module in modules:
            stage(module, parts, work)
        for name in ('ORDER.ASM', 'LINK.RSP'):
            shutil.copyfile(LINK / name, work / name)
        shutil.copyfile(args.toolchain / 'BC/LIB/C0L.OBJ', work / 'C0L.OBJ')
        members = library_members((args.toolchain / 'BC/LIB/CL.LIB').read_bytes())
        for member in json.loads((LINK / 'runtime.json').read_text())['members']:
            name, data = members[member['ordinal']]
            if name != member['name']:
                raise SystemExit('CL.LIB: member %d is %s, not %s' % (member['ordinal'], name, member['name']))
            (work / member['input']).write_bytes(data)
        # The sound driver code goes through assembly text, which is changed in one respect.
        through = [m for m in modules if 'compiler_assembly' in m]
        listings = [m['build_directory'] + '/' + m['compiler_assembly']['assembly'] for m in through]
        run(work, args, 'PREPARE.BAT', [line for m in through for line in (
            'cd \\' + m['build_directory'], m['compiler_assembly']['command'], 'cd \\')], listings)
        for listing in listings:
            trailing_nops(work / listing)
        run(work, args, 'BUILD.BAT', [line for m in modules for line in (
            'cd \\' + m['build_directory'], m['command'], 'copy %s \\%s > COPY.TXT' % (m['object'], m['input']), 'cd \\')] +
            ['tasm /ml ORDER.ASM > ORDER.TXT', 'tlink /c /i /m /s @LINK.RSP > LINK.TXT'],
            [m['input'] for m in modules] + ['SETUP.EXE', 'SETUP.MAP'])
        print('%d modules compiled and linked in %d s' % (len(modules), time.time() - started))
        borland.deliver(work, ['SETUP.EXE', 'SETUP.MAP'], 'setup-v1.0', expected)


if __name__ == '__main__':
    main()

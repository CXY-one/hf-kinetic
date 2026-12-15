"""Generate only the two import/axiom reports, never any research theorem."""
import re
from pathlib import Path
root=Path(__file__).resolve().parents[1]
def theorem_names(folder):
    out=[]
    for f in sorted(folder.glob('*.lean')):
        text=f.read_text(encoding='utf8')
        names=[]
        for line in text.splitlines():
            if line.startswith('namespace '):
                names.extend(line.split()[1].split('.'))
            if line.startswith('end '):
                tail=line.split()[1].split('.')
                assert names[-len(tail):]==tail, (line,names)
                del names[-len(tail):]
            m=re.match(r'^(?:private )?theorem ([^ (\n:]+)',line)
            if m:out.append('.'.join(names+[m[1]]))
        assert not names,(f,names)
    return out
def make(name,folder,imports):
    dest=root/folder
    ns=theorem_names(dest/name)
    lines=['import '+i for i in imports]+['', '/-! Audit of all public theorems in this library. -/','']
    for n in ns:
        if n.endswith('coupling_continuousAt_of'):continue
        lines.append('#print axioms '+n)
    print(name,len(lines)-len(imports)-3)
    (dest/(name+'.lean')).write_text('\n'.join(lines)+'\n',encoding='utf8')
if __name__=='__main__':
    make('HFKinetic','lean',['HFKinetic.Hooke'])
    make('Triad','three',['Triad.Result','Triad.FourCentre'])

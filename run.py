"""Run from the delivered directory. Default: certificates and saved-result checks."""
import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
sys.dont_write_bytecode = True
import zipfile
from pathlib import Path
from math import isfinite

from scripts.lean_evidence import verify as verify_lean_evidence

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "results"
WORK = ROOT / "work"
ALLOWED = {"propext", "Quot.sound", "Classical.choice"}
def require(cond, message):
    if not cond:
        raise RuntimeError(message)
def read(name):
    return json.loads((OUT/name).read_bytes())
def run(cmd, env, cwd=ROOT, log=None):
    print("+", " ".join(map(str,cmd)),flush=True)
    if log:
        dest = WORK/("replay-"+log)
        with dest.open("wb") as f:
            result=subprocess.run(cmd,cwd=cwd,env=env,stdout=f,stderr=subprocess.STDOUT)
        require(result.returncode==0, "See "+str(dest))
        return dest.read_text(encoding="utf8")
    subprocess.run(cmd,cwd=cwd,env=env,check=True)
def environments():
    env=os.environ.copy()
    for n in ["TMP","TEMP","TMPDIR"]: env[n]=str(WORK)
    for n in ["OMP_NUM_THREADS","OPENBLAS_NUM_THREADS","MKL_NUM_THREADS"]:env[n]="1"
    env.update(PYTHONUTF8="1",PYTHONDONTWRITEBYTECODE="1",LEAN_NUM_THREADS="3", HF_THREADS="2")
    env.pop("PYTHONOPTIMIZE",None)
    return env
def audit(log, project, name, expected):
    require("Build completed successfully" in log, "No successful build marker: "+project)
    require(not re.search(r"warning:|error:|sorryAx|Lean\.ofReduceBool",log,re.I), "unaccepted output: "+project)
    index=(ROOT/project/(name+".lean")).read_text(encoding="utf8")
    roots=set(re.findall(r"^#print axioms (\S+)",index,re.M))
    deps=re.findall(r"'([^']+)' depends on axioms:\s*\[([^\]]*)\]",log)
    bare=set(re.findall(r"'([^']+)' does not depend on any axioms",log))
    for th,ax in deps:
        require({k.strip() for k in ax.split(",") if k.strip()}<=ALLOWED, (th,ax))
    require(roots==bare|{k for k,v in deps} and len(roots)==expected, ("axiom coverage",project,len(roots)))
    files=[ROOT/project/(name+".lean"),ROOT/project/"Audit.lean",*sorted((ROOT/project/name).glob("*.lean"))]
    for p in files:
        src=p.read_text(encoding="utf8")
        require(not re.search(r"\b(sorry|admit|native_decide|sorryAx)\b|^\s*(?:private\s+)?axiom\s",src,re.M),str(p))
    return len(roots)
def union_audit(log):
    require("error:" not in log and "warning:" not in log, "audit error")
    vals=set(re.findall(r"^AUDIT_AXIOM\|([^\s]+)",log,re.M))
    require(vals==ALLOWED,("transitive dependency",vals))
    require(log.count("AUDITED_DECLARATIONS|")==1 and log.count("AUDITED_THEOREMS|")==1,
            "Missing audit counts")
    return {k:int(v) for k,v in re.findall(r"AUDITED_(DECLARATIONS|THEOREMS)\|(\d+)",log)}
def fei_check():
    src=ROOT/"vendor/fei"
    files=[*src.glob("*.lean"),*(src/"Research").rglob("*.lean"),
           src/"lean-toolchain",src/"lakefile.toml",src/"lake-manifest.json"]
    require(len(files)==135 and all(p.is_file() for p in files),"Incomplete Fei distribution")
    path=WORK/"feizip.zip"
    if path.is_file():
        require(hashlib.sha256(path.read_bytes()).hexdigest()=="8efbf5a9365f8bac50db24374b4d5a8185c22902ae506f93ace8423722b8a44c","wrong archive")
        with zipfile.ZipFile(path) as z:
            require(all(z.read(f.relative_to(src).as_posix())==f.read_bytes() for f in files),
                    "Fei source mismatch")
    require((ROOT/"external/CLB.lean").read_bytes()==(ROOT/"three/Triad/FourCentre.lean").read_bytes(),"corollary mismatch")
    return {"source_and_config":len(files),"archive_compared_this_run":path.is_file()}


def check_dependencies(p):
    for f in (p/"lake-manifest.json", p/".lake/package-overrides.json"):
        if not f.is_file():
            require(f.name=="package-overrides.json", "Missing manifest")
            continue
        for d in json.loads(f.read_bytes())["packages"]:
            if d["type"]=="git":
                require(re.fullmatch("[0-9a-f]{40}",d["rev"]), "Unpinned dependency")
            else:
                require(d["type"]=="path", "Unexpected dependency type")
                path=(p/d["dir"]).resolve()
                require(path.is_relative_to(ROOT) and path.is_dir(), "Missing in-tree dependency "+str(path))


def lean_check(env,rebuild):
    result={}
    for project,name,expected in [("lean","HFKinetic",72),("three","Triad",53)]:
        e=env.copy()
        p=ROOT/project
        lake_bin="lake"
        root=WORK/"fei"/"toolchain"
        if project=="three" and (root/"bin/lake.exe").is_file():
            e.update(LEAN_SYSROOT=str(root),LAKE_HOME=str(root),PATH=str(root/"bin")+os.pathsep+env["PATH"],
                     MATHLIB_CACHE_DIR=str(WORK/"fei/.cache"),LAKE_CACHE_DIR=str(WORK/"fei/.lake-cache"))
            lake_bin=str(root/"bin/lake.exe")
        if rebuild:
            check_dependencies(p)
            run([lake_bin,"--version"],e,p)
            build=run([lake_bin,"--wfail","build"],e,p,project+"-build.txt")
            raw=run([lake_bin,"env","lean","-DwarningAsError=true","Audit.lean"],e,p,project+"-audit.txt")
        else:
            build=(OUT/(project+"-build.txt")).read_text(encoding="utf8")
            raw=(OUT/(project+"-audit.txt")).read_text(encoding="utf8")
        result[project]={"public":audit(build,project,name,expected),**union_audit(raw)}
    result['Fei']=fei_check()
    result['Fei_archive_audit']=union_audit((OUT/'external-fei-axioms.txt').read_text(encoding='utf8'))
    require("Build completed successfully" in (OUT/'external-fei-build.txt').read_text(encoding='utf8'),'external build')
    return result
def check_diagnostics(r):
    """Check the selected two-column gradient and separate Ritz diagnostics."""
    tol=r["UHF_selection_tol"]
    require(tol==5e-11 and len(r["UHF_starts"])>0,"UHF selection data missing")
    selected,delta=0,0.
    for i,(change,_,_,_) in enumerate(r["UHF_starts"]):
        if change<delta-tol:
            selected,delta=i,change
    require(r["UHF_selected_start"]==selected and
            r["UHF_selected_gradient"]==r["UHF_starts"][selected][3],"wrong UHF gradient or start")
    diagnostics=r["Davidson"]
    expected={"singlet"}
    if r["triplet_solved"]:
        expected.add("triplet")
    else:
        require(r["triplet_lower_minus_singlet"]>1e-6,"missing triplet solve")
    if r["GHF_complement"] is not None:
        expected.update(("complement_singlet","complement_triplet"))
    require(set(diagnostics)==expected,"incomplete Davidson record")
    for label,d in diagnostics.items():
        sector="antisymmetric" if label.endswith("triplet") else "symmetric"
        require(d["sector"]==sector and d["starts"] and type(d["conv"]) is bool
                and isfinite(d["lower_bound_fp"]) and d["ritz"]>=d["lower_bound_fp"]-1e-7
                and 0<=d["residual"]<(5e-6 if label.startswith("complement") else 2e-7),
                "inconsistent Davidson result: "+label)
    require(diagnostics["singlet"]["residual"]==r["singlet_residual"],"residual mismatch")
    return len(diagnostics),sum(not d["conv"] for d in diagnostics.values())


def records():
    require(read('hooke_certificate.json')['status']=='PASS' and read('hooke_independent.json')['result']=='PASS','Hooke failed')
    require(read('constants.json')['status']=='PASS','constants failed')
    require(read('hubbard_exact_certificate.json')['hopping']['T_C']=='-66032/990089','dimer failed')
    q=read('hubbard_scan.json')
    require(q['count']==21720 and len(q['four_site']['rows'])==144,'lattice count')
    summary={'lattice':q['count'],'four_site':len(q['four_site']['rows'])}
    for key,n in [('scan',630),('probe',36)]:
        rr=read('continuum_1d_'+key+'.json')['runs']
        require(len(rr)==n and all(r['E_CI']<=r['E_UHF_best']+1e-8 and r['E_UHF_best']<=r['E_RHF']+1e-8
                                  and r['CI_residual']<2e-8 and r['RHF_dual_gap_fp']<1e-8 for r in rr),'1D '+key)
        summary['1D_'+key]=n
    total=solves=unconverged=0
    for key,n in [('check',5),('controls',24),('scout',25),('tune',464),('series',16),('refine',18),
                  ('lowZ',24),('highL',9),('second_basis',28)]:
        rows=read('coulomb3d_'+key+'.json')['rows']
        require(len(rows)==n,'3D '+key)
        for r in rows:
            count,failed=check_diagnostics(r)
            solves+=count
            unconverged+=failed
            if key=="check":
                require(abs(r["direct_T_error"])<1e-7 and abs(r["direct_E_error"])<5e-8
                        and abs(r["GHF_complement"]["dense_bottom"]-
                                r["GHF_complement"]["estimated_bottom"])<1e-6,"dense check")
            eps=2e-7*r['scale']
            require(r["E_singlet"]<=r["E_UHF_best"]+eps and r["E_UHF_best"]<=r["E_RHF"]+eps and
                    r['singlet_residual']<2e-7 and abs(r['RHF_dual_gap_fp'])<1e-7 and
                    abs(r['T_singlet']-r['T_RHF']-r['Tc_RHF'])<eps,('3D',key,r['label']))
        total+=len(rows)
    summary['3D_rows_including_repeats']=total
    summary.update(Davidson_calls=solves,Davidson_conv_false=unconverged)
    q=read('radial3d.json')['rows']
    require(len(q)==12 and all(r['CI_residual']<1e-8 and r['Tc_RHF']<0 for r in q),'radial')
    summary['radial_3D']=len(q)
    d=read('hooke_probe.json')
    require(len(d['radial'])==57 and len(d['Gaussian_UHF_trials'])==17 and
            all(r['scaled_Tc_RHF']>0 for r in d['radial']),'Hooke grid')
    summary['hooke_grids']=57
    return summary
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--check',action='store_true',help='read existing evidence only')
    p.add_argument('--full',action='store_true',help='repeat all numerical experiments, including large CI')
    p.add_argument('--lean',action='store_true',help='run strict builds and full declaration audits in the two local projects')
    args=p.parse_args()
    if args.check and (args.full or args.lean):p.error('--check is read-only')
    if not __debug__:raise RuntimeError('Run without -O')
    env=environments()
    # A new build can test edited sources, but never overwrites the release manifest.
    if not args.lean:
        print("Lean evidence SHA-256 files:",verify_lean_evidence())
    if not args.check:
        WORK.mkdir(exist_ok=True)
        for s in ['hubbard_exact_certificate','constants','hooke_certificate','hooke_independent','radial_constants']:
            run([sys.executable,'scripts/'+s+'.py'],env)
    if args.full:
        for s in [['hubbard_scan'],['hooke_probe'],['continuum_1d_probe','scan'],['continuum_1d_probe'],['radial3d'],
                  ['coulomb3d','check','controls','scout','tune','series','refine','lowZ','highL','second_basis']]:
            run([sys.executable,'scripts/'+s[0]+'.py',*s[1:]],env)
    d=dict(result="PASS",lean_mode="replay" if args.lean else "saved_logs",lean=lean_check(env,args.lean),
           records=records(),fresh_certificates=not args.check,full_numerics=args.full)
    if not args.check:(OUT/'verification.json').write_text(json.dumps(d,indent=2)+'\n',encoding='utf8')
    print(json.dumps(d,indent=2))
if __name__=='__main__':main()

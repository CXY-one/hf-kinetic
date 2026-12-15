import HFKinetic.Global
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Algebra.Order.Field
import Mathlib.Tactic.FunProp

noncomputable section
open Complex
namespace HFKinetic

noncomputable def kin (t : ℝ) (z : Pair) : ℝ := hop t z / mass z
noncomputable def occupation (z : Pair) : ℝ := leftN z / mass z
noncomputable def energy (t U d : ℝ) (z : Pair) : ℝ := ham t U d z / mass z

theorem rational_dimer :
    ∃ e f : Pair,
      lowest 1 (5887/2040) (2849/680) e ∧
      globalHF 1 (5887/2040) (2849/680) f ∧
      energy 1 (5887/2040) (2849/680) e = -116/51 ∧
      energy 1 (5887/2040) (2849/680) f = -1129/510 ∧
      kin 1 e - kin 1 f = -66032/990089 ∧
      occupation e - occupation f = -55993/990089 ∧
      kin 1 e < kin 1 f := by
  have ex := exact_ground 1 (5887/2040) (2849/680) (68/33) (40/187) (116/51)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  have gh := shell_minimum 1 (5887/2040) (by norm_num) (by norm_num)
    (by norm_num [exch,delta])
  rw [show detune 1 (5887/2040)=2849/680 by norm_num [detune]] at gh
  have sv := singlet_values (68/33) (40/187) 1
  have sh := shell_values (2/5) 1
  refine ⟨_,_,ex.1,gh.1,?_,?_,?_,?_,?_⟩
  · unfold energy
    rw [ex.2,sv.1]; norm_num
  · unfold energy
    rw [gh.2,sh.1]; norm_num [shellE,delta,exch]
  · unfold kin
    rw [sv.1,sv.2.1,sh.1,sh.2.1]; norm_num
  · unfold occupation
    rw [sv.1,sv.2.2,sh.1,sh.2.2]; norm_num
  · unfold kin
    rw [sv.1,sv.2.1,sh.1,sh.2.1]; norm_num

noncomputable def secular (t U d s : ℝ) : ℝ :=
  s*(s+U-d)*(s+U+d)-2*t^2*((s+U+d)+(s+U-d))

theorem isolate (t U d l r : ℝ) (ht : 0 < t)
    (h₁ : 0 < l+U-d) (h₂ : 0 < l+U+d) (hlr : l ≤ r)
    (hleft : secular t U d l < 0) (hright : 0 < secular t U d r) :
    ∃ s a b : ℝ, l < s ∧ s < r ∧ 0 < a ∧ 0 < b ∧
      (s+U-d)*a=2*t ∧ (s+U+d)*b=2*t ∧ s=t*(a+b) ∧
      lowest t U d (singlet a b) := by
  have hc : Continuous (secular t U d) := by unfold secular; fun_prop
  obtain ⟨s,⟨hs,hs'⟩,hz⟩ :=
    intermediate_value_Icc hlr hc.continuousOn (show (0 : ℝ) ∈
      Set.Icc (secular t U d l) (secular t U d r) from ⟨hleft.le,hright.le⟩)
  have sg : l<s := lt_of_le_of_ne hs (by intro e; rw [e,hz] at hleft; linarith)
  have ss : s<r := lt_of_le_of_ne hs' (by intro e; rw [← e,hz] at hright; linarith)
  have ha : 0 < s+U-d := by linarith
  have hb : 0 < s+U+d := by linarith
  have hsa : (s+U-d)*(2*t/(s+U-d))=2*t := by field_simp
  have hsb : (s+U+d)*(2*t/(s+U+d))=2*t := by field_simp
  have H : s=t*(2*t/(s+U-d)+2*t/(s+U+d)) := by
    unfold secular at hz
    field_simp
    linear_combination hz
  have pa := div_pos (mul_pos (by norm_num : (0:ℝ)<2) ht) ha
  have pb := div_pos (mul_pos (by norm_num : (0:ℝ)<2) ht) hb
  exact ⟨s,_,_,sg,ss,pa,pb,hsa,hsb,H,(exact_ground _ _ _ _ _ _ ht pa pb hsa hsb H).1⟩

theorem two_centre_limit :
    ∃ e f : Pair,
    lowest (635/2436) (5/8) 1 e ∧ globalHF (635/2436) (5/8) 1 f ∧
    kin (635/2436) e - kin (635/2436) f < -(13/1000) := by
  obtain ⟨s,a,b,sl,_,ap,bp,sa,sb,st,ex⟩ := isolate (635/2436) (5/8) 1
    (618557/1000000) (618558/1000000)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num [secular]) (by norm_num [secular])
  have gh := (shell_minimum (635/2436) (5/8) (by norm_num)
    (by norm_num) (by norm_num [delta,exch])).1
  rw [show detune (635/2436) (5/8)=1 by norm_num [detune]] at gh
  have amax : a < 214056/100000 := by nlinarith [mul_lt_mul_of_pos_right sl ap]
  have bmax : b < 23238/100000 := by nlinarith [mul_lt_mul_of_pos_right sl bp]
  have qa := pow_le_pow_left₀ ap.le amax.le 2
  have qb := pow_le_pow_left₀ bp.le bmax.le 2
  have sv := singlet_values a b (635/2436)
  have sh := shell_values (2/5) (635/2436)
  refine ⟨_,_,ex,gh,?_⟩
  unfold kin
  rw [sv.1,sv.2.1,sh.1,sh.2.1,sub_lt_iff_lt_add]
  apply (div_lt_iff₀ (by positivity : 0<a^2+2+b^2)).2
  linarith

theorem concentration_dimer :
    ∃ e f : Pair, lowest 1 (152/25) (9429/1450) e ∧
      globalHF 1 (152/25) (9429/1450) f ∧ occupation e < 193/125 ∧
      occupation f = 50/29 ∧ delta 1 - 2*exch (152/25) = 69/8410 := by
  obtain ⟨s,a,b,sl,su,ap,bp,sa,sb,_,ex⟩ := isolate 1 (152/25) (9429/1450)
    (170263/100000) (170265/100000)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num [secular]) (by norm_num [secular])
  have gh := (shell_minimum 1 (152/25) (by norm_num)
    (by norm_num) (by norm_num [delta,exch])).1
  rw [show detune 1 (152/25)=9429/1450 by norm_num [detune]] at gh
  have amax : a < 15627/10000 := by nlinarith [mul_lt_mul_of_pos_right sl ap]
  have bmin : 14/100 < b := by nlinarith [mul_lt_mul_of_pos_right su bp]
  have qa := pow_le_pow_left₀ ap.le amax.le 2
  have qb := pow_le_pow_left₀ (by norm_num : (0:ℝ)≤14/100) bmin.le 2
  have sv := singlet_values a b 1
  have sh := shell_values (2/5) 1
  refine ⟨_,_,ex,gh,?_,?_,by norm_num [delta,exch]⟩
  · unfold occupation
    rw [sv.1,sv.2.2]
    apply (div_lt_iff₀ (by positivity : 0 < a^2+2+b^2)).2
    linarith
  · unfold occupation
    rw [sh.1,sh.2.2]; norm_num
end HFKinetic

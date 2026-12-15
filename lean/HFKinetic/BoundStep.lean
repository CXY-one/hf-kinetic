import HFKinetic.HookeForms

noncomputable section
namespace HFKinetic.Hooke

theorem mulStepLo {X b c lo a d k : ℝ}
    (h : lo ≤ X) (h0 : 0 ≤ X) (hb : b ≤ a) (hc : d ≤ c)
    (hz : 0 ≤ b) (hv : k ≤ d+lo*b) : k ≤ c + X*a := by
  exact hv.trans (add_le_add hc (mul_le_mul h hb hz h0))

theorem mulStepHi {X b c hi a d k : ℝ}
    (h : X ≤ hi) (h0 : 0 ≤ X) (hb : b ≤ a) (hc : d ≤ c)
    (hz : b ≤ 0) (hv : k ≤ d+hi*b) : k ≤ c + X*a := by
  exact hv.trans (add_le_add hc ((mul_le_mul_of_nonpos_right h hz).trans
    (mul_le_mul_of_nonneg_left hb h0)))

end HFKinetic.Hooke

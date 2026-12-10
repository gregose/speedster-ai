import unittest
import numpy as np
import trimesh

from diff_stl import compare


class SolidDiffTests(unittest.TestCase):
    def setUp(self):
        self.base = trimesh.creation.box([2, 2, 2])
        self.allowed = trimesh.creation.box([2, 4, 4])
        self.allowed.apply_translation([2, 0, 0])

    def test_inside_addition_and_retessellation(self):
        larger = trimesh.creation.box([3, 2, 2])
        larger.apply_translation([0.5, 0, 0])
        report, _ = compare(self.base, larger.subdivide(), self.allowed)
        self.assertEqual(report["status"], "accepted")
        self.assertAlmostEqual(report["volumes_mm3"]["added"], 4)
        self.assertAlmostEqual(report["volumes_mm3"]["removed"], 0)
        np.testing.assert_allclose(report["diagnostic_bounds_mm"]["added"],
                                   [[1, -1, -1], [2, 1, 1]])

    def test_deliberate_out_of_region_change(self):
        moved = self.base.copy()
        moved.apply_translation([0, 0.5, 0])
        report, _ = compare(self.base, moved, self.allowed)
        self.assertEqual(report["status"], "out-of-region")
        self.assertGreater(report["volumes_mm3"]["added-outside"], 1)
        self.assertGreater(report["volumes_mm3"]["removed-outside"], 1)

    def test_invalid_input_never_accepted(self):
        broken = self.base.copy()
        broken.update_faces(np.arange(len(broken.faces)-1))
        report, _ = compare(self.base, broken, self.allowed)
        self.assertEqual(report["status"], "inconclusive")
        self.assertFalse(report["candidate"]["valid"])

    def test_invalid_allowed_region_never_accepted(self):
        mask = self.allowed.copy()
        mask.update_faces(np.arange(len(mask.faces)-1))
        report, _ = compare(self.base, self.base, mask)
        self.assertEqual(report["status"], "inconclusive")
        self.assertIn("allowed-region", report["reason"])


if __name__ == "__main__":
    unittest.main()

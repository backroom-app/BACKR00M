import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

from PIL import Image, ImageDraw
import workflow as w


class WorkflowTests(unittest.TestCase):
    def image(self):
        image = Image.new('RGB', (100, 100), 'black')
        ImageDraw.Draw(image).rectangle((20, 25, 60, 35), fill='white')
        return image

    def test_identical_is_zero(self):
        image = self.image()
        result = w.measure(image, image.copy(), {'text': (0, 0, 100, 100)})['text']
        self.assertEqual(result['score'], 0)
        self.assertEqual(result['rgbMAE'], 0)
        self.assertEqual(result['inkDelta'], dict(xPixels=0, yPixels=0, widthPixels=0, heightPixels=0))

    def test_detects_one_pixel_translation(self):
        image = self.image()
        shifted = Image.new('RGB', image.size)
        shifted.paste(image, (0, 1))
        result = w.measure(image, shifted, {'text': (0, 0, 100, 100)})['text']
        self.assertGreater(result['score'], 0)
        self.assertEqual(result['inkDelta']['yPixels'], 1)

    def test_wrong_dimensions_rejected(self):
        with self.assertRaisesRegex(ValueError, 'resizing is forbidden'):
            w.measure(self.image(), Image.new('RGB', (99, 100)), {'text': (0, 0, 50, 50)})

    def test_invalid_and_empty_regions_rejected(self):
        image = self.image()
        for regions in ({}, {'text': (-1, 0, 50, 50)}, {'text': (0, 0, 101, 50)}):
            with self.assertRaises(ValueError):
                w.measure(image, image, regions)

    def test_unmeasured_changes_not_scored(self):
        image = self.image()
        changed = image.copy()
        ImageDraw.Draw(changed).rectangle((80, 80, 90, 90), fill='red')
        self.assertEqual(w.measure(image, changed, {'text': (0, 0, 70, 70)})['text']['score'], 0)

    def test_blank_render_penalized(self):
        image = self.image()
        self.assertGreater(w.measure(image, Image.new('RGB', image.size),
                                     {'text': (0, 0, 100, 100)})['text']['score'], 0.5)

    def test_source_parameters_safe(self):
        source = (w.ROOT / 'AppleMusicReplica/Views/Album/AlbumDetailView.swift').read_text()
        for name, (literal, default, low, high) in w.PARAMETERS.items():
            value = (default + 1) % 4 if name in w.WEIGHT_LITERALS or name == 'dots_weight' else default + 0.1
            revised = w.parameterized_source(source, {name: value})
            self.assertNotEqual(revised, source)
            self.assertEqual(source.count(literal), 1)
        for parameters in ({'bogus': 2}, {'artist_font': 100}, {'artist_font': float('nan')}):
            with self.assertRaises(ValueError):
                w.parameterized_source(source, parameters)
        with self.assertRaises(ValueError):
            w.parameterized_source(source + '\nText(album.artists)\n            .font(.system(size: 13))', {'artist_font': 14})

    def test_dynamic_build_keeps_defaults(self):
        source = (w.ROOT / 'AppleMusicReplica/Views/Album/AlbumDetailView.swift').read_text()
        revised = w.dynamic_source(source)
        for name in w.PARAMETERS:
            method = 'weight' if name in w.WEIGHT_LITERALS or name == 'dots_weight' else 'value'
            self.assertEqual(revised.count(f'AlbumSnapshotTuning.shared.{method}("{name}"'), 1)
        self.assertNotIn('AlbumSnapshotTuning', source)

    def test_comparison_artifacts(self):
        with tempfile.TemporaryDirectory() as directory:
            directory = Path(directory)
            image = self.image()
            image.save(directory / 'ref.png')
            image.save(directory / 'ours.png')
            result = w.compare(directory / 'ref.png', directory / 'ours.png', directory,
                               {'text': (0, 0, 100, 100)})
            self.assertEqual(result['score'], 0)
            self.assertTrue((directory / 'overlay.png').exists())
            self.assertTrue((directory / 'diff.png').exists())
            self.assertEqual(json.loads((directory / 'comparison.json').read_text())['score'], 0)


if __name__ == '__main__':
    unittest.main()

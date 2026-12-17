"""Regressão da apresentação: python -m unittest discover -s tcc/tests -p test_defesa.py -v."""

from html import unescape
from pathlib import Path
import re
import unittest


TCC = Path(__file__).resolve().parents[1]


class DefesaTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.html = (TCC / "defesa.html").read_text()
        cls.script = (TCC / "roteiro-defesa.md").read_text()
        cls.slides = re.findall(r"<section\b[^>]*>.*?</section>", cls.html, re.S)

    def test_order_and_removed_slides(self):
        self.assertEqual(len(self.slides), 21)
        for position, identifier in (
            (2, "agenda"),
            (3, "titulo-objetivos"),
            (4, "titulo-definicao"),
            (5, "prototype-overview"),
            (6, "titulo-03"),
            (7, "toroid-fabrication"),
            (8, "titulo-04"),
            (9, "primary-fabrication"),
            (10, "primary-supply"),
            (11, "lab-sparkgap"),
            (12, "lab-primary"),
            (13, "resonance-gif-slide"),
            (17, "titulo-10"),
        ):
            self.assertIn(f'id="{identifier}"', self.slides[position - 1])
        self.assertNotIn('id="lab-resonance"', self.html)
        self.assertNotIn('id="titulo-origem"', self.html)
        self.assertNotIn('id="titulo-08"', self.html)
        self.assertNotIn('id="titulo-09"', self.html)
        self.assertNotIn('id="titulo-problemas"', self.html)
        for slide in self.slides[1:]:
            self.assertNotIn('class="eyebrow', slide)

    def test_agenda_links_point_to_section_starts(self):
        agenda = self.slides[1]
        links = re.findall(r'class="agenda-item" href="#(\d{2})"', agenda)
        self.assertEqual(links, ["03", "06", "11", "14", "17", "19"])

    def test_six_component_markers_match_buttons(self):
        overview = self.slides[4]
        markers = re.findall(r'<span class="marker[^"]*" data-part="(\d+)"', overview)
        buttons = re.findall(r'<button[^>]*data-part="(\d+)"', overview)
        self.assertEqual(markers, ["1", "2", "3", "4", "5", "6"])
        self.assertEqual(markers, buttons)
        self.assertIn("Banco capacitivo (MMC)", overview)
        self.assertIn("Fonte primária de alta tensão", overview)

    def test_local_media_exist_and_ids_are_unique(self):
        for source in re.findall(r'\bsrc="([^"]+)"', self.html):
            if source.startswith(("data:", "https:")):
                continue
            with self.subTest(source=source):
                self.assertTrue((TCC / unescape(source)).is_file())
        identifiers = re.findall(r'\bid="([^"]+)"', self.html)
        self.assertEqual(len(identifiers), len(set(identifiers)))

    def test_script_titles_and_timing_follow_deck(self):
        sections = re.findall(
            r"^## (\d{2})\. (.*?) \((\d+:\d{2}) a (\d+:\d{2})\)$",
            self.script,
            re.M,
        )
        self.assertEqual(len(sections), len(self.slides))
        previous_end = "0:00"
        for index, (number, title, start, end) in enumerate(sections):
            self.assertEqual(int(number), index + 1)
            self.assertEqual(start, previous_end)
            self.assertIn(f"defesa.html#{number}", self.script)
            if index:
                heading = re.search(r"<h2[^>]*>(.*?)</h2>", self.slides[index], re.S)
                self.assertEqual(title, unescape(heading.group(1)))
            previous_end = end
        self.assertEqual(previous_end, "17:25")

    def test_photos_follow_the_matching_animation(self):
        self.assertIn("assets/fotos/espiral-e-tomada.jpg", self.slides[8])
        self.assertIn("assets/fotos/centelhador-superior.jpg", self.slides[10])
        self.assertIn("assets/fotos/espiral-e-tomada.jpg", self.slides[11])
        self.assertNotIn("assets/fotos/centelhador-superior.jpg", self.slides[11])

    def test_resonance_uses_a_local_looping_gif(self):
        self.assertIn('id="resonance-gif"', self.slides[12])
        self.assertIn("virtualbrain-ressonancia-20s-38s.gif", self.slides[12])
        self.assertNotIn("<video", self.slides[12])
        source = TCC / "assets/videos/virtualbrain-ressonancia-20s-38s.gif"
        data = source.read_bytes()
        self.assertEqual(data[:6], b"GIF89a")
        self.assertIn(b"NETSCAPE2.0\x03\x01\x00\x00", data)

    def test_closing_slide_loops_local_video(self):
        closing = self.slides[-1]
        self.assertIn('id="closing-video"', closing)
        self.assertIn('src="assets/videos/descarga-encerramento.mp4"', closing)
        self.assertIn("autoplay", closing)
        self.assertIn("loop", closing)
        self.assertIn("muted", closing)


if __name__ == "__main__":
    unittest.main()

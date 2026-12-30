#!/usr/bin/env python3
"""Makes images/photos/wristband.jpg, the hero image, from the photograph it is based on.

    python3 capture/hero.py SOURCE.jpg [images/photos/wristband.jpg]

SOURCE is "Back Again..." by Austin Kirk, https://www.flickr.com/photos/aukirk/16124468700/ (CC BY 2.0), in any
size: the 1024 px file Flickr gives without an account, or the original. See README, "Photography".

What it does to the photograph:
  1. mirrors it, so that the band is on the right, beside the headline;
  2. takes the three printed lines off the label and prints a fictional patient of the capture stack in their
     place (the photograph shows the name and the birth date of the photographer, and mirrored print reads wrong);
  3. gives the grey a slight cool tone;
  4. sets it at the right of a 3600 x 1300 canvas and continues its left edge as a blur, which lies under the
     overlay of the hero (.hero-photo::after in styles.css).

Needs Pillow and numpy.
"""
import math
import sys

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont, ImageOps

CANVAS_W, CANVAS_H = 3600, 1300
PHOTO_W = 1949                     # the photograph is 3:2, so this is its width at the height of the canvas
FONT = '/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf'
LINES = ['DE VRIES,PIETER', 'DOB: 02-01-1948', 'No. A-100871  M']   # Pieter de Vries of capture/feed.sh

# The label, in pixels of the mirrored photograph at PHOTO_W x CANVAS_H. The printed lines run from the bottom
# left to the top right. LEFT and RIGHT are the centre lines of the first and the third line: the point of
# their first glyph and their direction in degrees.
LEFT, LEFT_DEG = (1175, 845), -61.5
RIGHT, RIGHT_DEG = (1270, 875), -62.5
ACROSS = (0.875, 0.485)            # unit vector across the lines, from the first line to the third
LINE_GAP = 49                      # distance between two lines
LENGTH, LEAD_IN = 470, 22          # how far the print reaches along the lines, and where it starts
MARGIN_LEFT, MARGIN_RIGHT = 26, 20  # room beside the first and the third line; a barcode is close on the right
SHORT = 392                        # the first two lines of the old print end here, below a blurred block of numbers


def unit(degrees):
    r = math.radians(degrees)
    return math.cos(r), math.sin(r)


def point(origin, direction, along, across):
    return (origin[0] + direction[0] * along + ACROSS[0] * across,
            origin[1] + direction[1] * along + ACROSS[1] * across)


def perspective(quad, width, height):
    """Coefficients for Image.transform that lay a flat width x height image onto quad (TL, TR, BR, BL)."""
    rows, values = [], []
    for (x, y), (u, v) in zip(quad, [(0, 0), (width, 0), (width, height), (0, height)]):
        rows.append([x, y, 1, 0, 0, 0, -u * x, -u * y])
        rows.append([0, 0, 0, x, y, 1, -v * x, -v * y])
        values += [u, v]
    return list(np.linalg.solve(np.array(rows, float), np.array(values, float)))


def ramp(width, height, start, power):
    """A mask that is black up to `start` (a share of the width) and rises to white at the right edge."""
    row = Image.new('L', (width, 1))
    row.putdata([int(255 * max(0.0, (x / width - start) / (1 - start)) ** power) for x in range(width)])
    return row.resize((width, height))


def repaint_label(photo):
    left, right = unit(LEFT_DEG), unit(RIGHT_DEG)

    # the old print comes off: inside this outline the label is replaced by itself without its dark strokes
    outline = [point(LEFT, left, -LEAD_IN, -MARGIN_LEFT), point(LEFT, left, 200, -MARGIN_LEFT - 4),
               point(LEFT, left, SHORT, -48), point(LEFT, left, SHORT, 30), point(LEFT, left, LENGTH, 30),
               point(RIGHT, right, LENGTH, MARGIN_RIGHT), point(RIGHT, right, -LEAD_IN, MARGIN_RIGHT)]
    mask = Image.new('L', photo.size, 0)
    ImageDraw.Draw(mask).polygon(outline, fill=255)
    blank = photo.filter(ImageFilter.MaxFilter(31)).filter(ImageFilter.GaussianBlur(14))
    photo = Image.composite(blank, photo, mask.filter(ImageFilter.GaussianBlur(5)))

    # the new print is drawn flat, three times the size, and then laid onto the label
    width, height, scale = LENGTH + LEAD_IN, 2 * LINE_GAP + MARGIN_LEFT + MARGIN_RIGHT, 3
    flat = Image.new('L', (width * scale, height * scale), 0)
    draw = ImageDraw.Draw(flat)
    font = ImageFont.truetype(FONT, 40 * scale)
    for i, line in enumerate(LINES):
        draw.text(((LEAD_IN - 12) * scale, (MARGIN_LEFT + i * LINE_GAP) * scale), line, font=font, fill=255, anchor='lm')
    flat = flat.resize((width, height), Image.LANCZOS)
    # the far end of the label is out of focus in the photograph
    flat = Image.composite(flat.filter(ImageFilter.GaussianBlur(4.5)), flat.filter(ImageFilter.GaussianBlur(1.5)),
                           ramp(width, height, 0.5, 1.5))
    quad = [point(LEFT, left, -LEAD_IN, -MARGIN_LEFT), point(LEFT, left, LENGTH, -MARGIN_LEFT),
            point(RIGHT, right, LENGTH, MARGIN_RIGHT), point(RIGHT, right, -LEAD_IN, MARGIN_RIGHT)]
    ink = flat.transform(photo.size, Image.PERSPECTIVE, perspective(quad, width, height), Image.BICUBIC)
    # thermal print is a little uneven
    grain = Image.effect_noise(photo.size, 26).filter(ImageFilter.GaussianBlur(0.8))
    ink = ImageChops.multiply(ink, grain.point(lambda v: min(255, 150 + v)))
    return Image.composite(Image.new('RGB', photo.size, (52, 52, 52)), photo, ink.point(lambda v: int(v * 0.86)))


def cool_tone(photo):
    grey = photo.convert('L')
    toned = ImageOps.colorize(grey, black=(14, 24, 38), white=(250, 252, 255), mid=(124, 131, 141))
    return Image.blend(grey.convert('RGB'), toned, 0.7)


def compose(photo):
    canvas = Image.new('RGB', (CANVAS_W, CANVAS_H))
    seam = CANVAS_W - photo.width
    canvas.paste(photo, (seam, 0))
    # the continuation: the photograph mirrored at its left edge, blurred, and blended in over 500 px at the seam
    piece, x = ImageOps.mirror(photo), seam
    while x > 0:
        take = min(piece.width, x)
        canvas.paste(piece.crop((piece.width - take, 0, piece.width, CANVAS_H)), (x - take, 0))
        x -= take
        piece = ImageOps.mirror(piece)
    overlap = 300
    left = canvas.crop((0, 0, seam + overlap, CANVAS_H))
    blurred = ImageChops.invert(ramp(left.width, CANVAS_H, 1 - 500 / left.width, 1))   # white, black at the seam
    canvas.paste(Image.composite(left.filter(ImageFilter.GaussianBlur(90)), left, blurred), (0, 0))
    canvas.paste(photo.crop((overlap, 0, photo.width, CANVAS_H)), (seam + overlap, 0))
    return canvas


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    out = sys.argv[2] if len(sys.argv) > 2 else 'images/photos/wristband.jpg'
    photo = ImageOps.mirror(Image.open(sys.argv[1]).convert('RGB')).resize((PHOTO_W, CANVAS_H), Image.LANCZOS)
    compose(cool_tone(repaint_label(photo))).save(out, quality=84, progressive=True, optimize=True)
    print(out)


if __name__ == '__main__':
    main()

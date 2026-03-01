package render.kanary.font.entry;

import render.kanary.font.glyph.Glyph;

public record DrawEntry(float atX, float atY, int color, Glyph toDraw) {
}

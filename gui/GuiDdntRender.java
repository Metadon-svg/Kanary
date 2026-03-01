package gui;

import com.mojang.blaze3d.systems.RenderSystem;
import net.minecraft.client.render.BufferBuilder;
import net.minecraft.client.render.BufferRenderer;
import net.minecraft.client.render.Tessellator;
import net.minecraft.client.gl.ShaderProgram;
import net.minecraft.client.gl.ShaderProgramKeys;
import net.minecraft.client.render.VertexFormat;
import net.minecraft.client.render.VertexFormats;
import net.minecraft.client.util.math.MatrixStack;
import org.joml.Matrix4f;
import render.ShaderUtil;
import render.ddnt.DrawEngine;
import render.ddnt.DrawEngineImpl;
import render.ddnt.font.FontRenderer;
import render.ddnt.font.Fonts;

public final class GuiDdntRender {

    private static final ThreadLocal<MatrixStack> CURRENT_STACK = new ThreadLocal<>();
    private static final DrawEngine DRAW_ENGINE = new DrawEngineImpl();
    private static final Tessellator TESSELLATOR = Tessellator.getInstance();
    private static final net.minecraft.client.gl.ShaderProgramKey WHITE_RECTANGLE_KEY =
        ShaderUtil.a("white_rectangle", VertexFormats.POSITION_COLOR, net.minecraft.client.gl.Defines.EMPTY);

    public static void begin(MatrixStack matrices) {
        CURRENT_STACK.set(matrices);
    }

    public static void end() {
        CURRENT_STACK.remove();
    }

    public static void drawText(Matrix4f matrix4f, String text, float x, float y, float size, int color) {
        MatrixStack stack = CURRENT_STACK.get();
        if (stack == null || text == null) return;
        FontRenderer font = Fonts.getSize((int) Math.max(4, Math.min(32, size)));
        if (font == null) return;
        float[] shaderColor = RenderSystem.getShaderColor();
        int a = (color >> 24) & 0xFF;
        if (shaderColor.length > 3 && shaderColor[3] < 1f)
            color = (color & 0x00FFFFFF) | ((int) (a * shaderColor[3]) << 24);
        RenderSystem.setShaderColor(1f, 1f, 1f, 1f);
        stack.push();
        stack.peek().getPositionMatrix().set(matrix4f);
        font.drawString(stack, text, x, y, color);
        stack.pop();
        if (shaderColor.length > 3)
            RenderSystem.setShaderColor(shaderColor[0], shaderColor[1], shaderColor[2], shaderColor[3]);
    }

    public static final int PANEL_COLOR = 0xF0181820;
    public static final int ELEMENT_COLOR = 0xF0202028;
    public static final int BORDER_COLOR = 0x40FFFFFF;

    public static void drawRect(Matrix4f matrix4f, float x, float y, float w, float h, int color) {
        float[] shaderColor = RenderSystem.getShaderColor();
        if (shaderColor.length > 3 && shaderColor[3] < 1f) {
            int a = (color >> 24) & 0xFF;
            color = (color & 0x00FFFFFF) | ((int) (a * shaderColor[3]) << 24);
        }
        RenderSystem.setShaderColor(1f, 1f, 1f, 1f);
        RenderSystem.enableBlend();
        RenderSystem.defaultBlendFunc();
        RenderSystem.disableDepthTest();
        BufferBuilder buffer = TESSELLATOR.begin(VertexFormat.DrawMode.QUADS, VertexFormats.POSITION_COLOR);
        DRAW_ENGINE.quad(matrix4f, buffer, x, y, w, h, color);
        BufferRenderer.drawWithGlobalProgram(buffer.end());
        RenderSystem.enableDepthTest();
        RenderSystem.disableBlend();
        if (shaderColor.length > 3)
            RenderSystem.setShaderColor(shaderColor[0], shaderColor[1], shaderColor[2], shaderColor[3]);
    }

    public static void drawRoundRect(Matrix4f matrix4f, float x, float y, float w, float h, float radius, int color) {
        if (radius <= 0f) {
            drawRect(matrix4f, x, y, w, h, color);
            return;
        }
        if (!drawRoundRectShader(matrix4f, x, y, w, h, radius, color, color, color, color)) {
            drawRect(matrix4f, x, y, w, h, color);
        }
    }

    public static void drawRectGradient(Matrix4f matrix4f, float x, float y, float w, float h,
            int colorTopLeft, int colorTopRight, int colorBottomLeft, int colorBottomRight) {
        float[] shaderColor = RenderSystem.getShaderColor();
        float alphaMul = shaderColor.length > 3 ? shaderColor[3] : 1f;
        if (alphaMul < 1f) {
            colorTopLeft = (colorTopLeft & 0x00FFFFFF) | (Math.min(255, (int)(((colorTopLeft >> 24) & 0xFF) * alphaMul)) << 24);
            colorTopRight = (colorTopRight & 0x00FFFFFF) | (Math.min(255, (int)(((colorTopRight >> 24) & 0xFF) * alphaMul)) << 24);
            colorBottomLeft = (colorBottomLeft & 0x00FFFFFF) | (Math.min(255, (int)(((colorBottomLeft >> 24) & 0xFF) * alphaMul)) << 24);
            colorBottomRight = (colorBottomRight & 0x00FFFFFF) | (Math.min(255, (int)(((colorBottomRight >> 24) & 0xFF) * alphaMul)) << 24);
        }
        RenderSystem.setShaderColor(1f, 1f, 1f, 1f);
        RenderSystem.enableBlend();
        RenderSystem.defaultBlendFunc();
        RenderSystem.disableDepthTest();
        RenderSystem.setShader(ShaderProgramKeys.POSITION_COLOR);
        BufferBuilder buffer = TESSELLATOR.begin(VertexFormat.DrawMode.QUADS, VertexFormats.POSITION_COLOR);
        DRAW_ENGINE.quadGradient(matrix4f, buffer, x, y, w, h, colorTopLeft, colorTopRight, colorBottomLeft, colorBottomRight);
        BufferRenderer.drawWithGlobalProgram(buffer.end());
        RenderSystem.enableDepthTest();
        RenderSystem.disableBlend();
        if (shaderColor.length > 3)
            RenderSystem.setShaderColor(shaderColor[0], shaderColor[1], shaderColor[2], shaderColor[3]);
    }

    public static void drawRoundRectGradient(Matrix4f matrix4f, float x, float y, float w, float h, float radius,
            int colorTopLeft, int colorTopRight, int colorBottomLeft, int colorBottomRight) {
        if (radius <= 0f) {
            drawRectGradient(matrix4f, x, y, w, h, colorTopLeft, colorTopRight, colorBottomLeft, colorBottomRight);
            return;
        }
        if (!drawRoundRectShader(matrix4f, x, y, w, h, radius,
                colorTopLeft, colorTopRight, colorBottomLeft, colorBottomRight)) {
            drawRectGradient(matrix4f, x, y, w, h, colorTopLeft, colorTopRight, colorBottomLeft, colorBottomRight);
        }
    }

    private static boolean drawRoundRectShader(Matrix4f matrix4f, float x, float y, float w, float h, float radius,
            int c1, int c2, int c3, int c4) {
        try {
            float[] shaderColor = RenderSystem.getShaderColor();
            float alphaMul = shaderColor.length > 3 ? shaderColor[3] : 1f;
            int a1 = (int) ((c1 >> 24 & 0xFF) * alphaMul);
            int a2 = (int) ((c2 >> 24 & 0xFF) * alphaMul);
            int a3 = (int) ((c3 >> 24 & 0xFF) * alphaMul);
            int a4 = (int) ((c4 >> 24 & 0xFF) * alphaMul);
            c1 = (c1 & 0x00FFFFFF) | (Math.min(255, a1) << 24);
            c2 = (c2 & 0x00FFFFFF) | (Math.min(255, a2) << 24);
            c3 = (c3 & 0x00FFFFFF) | (Math.min(255, a3) << 24);
            c4 = (c4 & 0x00FFFFFF) | (Math.min(255, a4) << 24);
            RenderSystem.setShaderColor(1f, 1f, 1f, 1f);
            RenderSystem.enableBlend();
            RenderSystem.defaultBlendFunc();
            RenderSystem.disableDepthTest();

            float margin = 0f;
            float qx = x - margin;
            float qy = y - margin;
            float qw = w + 2f * margin;
            float qh = h + 2f * margin;

            ShaderProgram shader = null;
            try {
                shader = RenderSystem.setShader(WHITE_RECTANGLE_KEY);
            } catch (Throwable t) { }
            if (shader != null) {
                try {
                    shader.getUniform("Size").set(w, h);
                    shader.getUniform("Offset").set(margin, margin);
                    shader.getUniform("CornerRadius").set(Math.min(radius, Math.min(w, h) * 0.5f));
                    shader.getUniform("BlurRadius").set(0f);
                    shader.getUniform("ShadowOffset").set(0f);
                    shader.getUniform("ShadowStrength").set(0f);
                    shader.getUniform("BorderThickness").set(0.4f);
                    shader.getUniform("BorderSoftness").set(1.2f);
                    shader.getUniform("EdgeSoftness").set(0.8f);
                    shader.getUniform("DitherStrength").set(0.008f);
                    shader.getUniform("Margin").set(0f);
                    shader.getUniform("NoiseStrength").set(0f);
                    shader.getUniform("GlobalAlpha").set(1f);
                    float r1 = (c1 >> 16 & 0xFF) / 255f;
                    float g1 = (c1 >> 8 & 0xFF) / 255f;
                    float b1 = (c1 & 0xFF) / 255f;
                    float a1f = (c1 >> 24 & 0xFF) / 255f;
                    float r2 = (c2 >> 16 & 0xFF) / 255f, g2 = (c2 >> 8 & 0xFF) / 255f, b2 = (c2 & 0xFF) / 255f, a2f = (c2 >> 24 & 0xFF) / 255f;
                    float r3 = (c3 >> 16 & 0xFF) / 255f, g3 = (c3 >> 8 & 0xFF) / 255f, b3 = (c3 & 0xFF) / 255f, a3f = (c3 >> 24 & 0xFF) / 255f;
                    float r4 = (c4 >> 16 & 0xFF) / 255f, g4 = (c4 >> 8 & 0xFF) / 255f, b4 = (c4 & 0xFF) / 255f, a4f = (c4 >> 24 & 0xFF) / 255f;
                    shader.getUniform("GradientColor1").set(r1, g1, b1, a1f);
                    shader.getUniform("GradientColor2").set(r2, g2, b2, a2f);
                    shader.getUniform("GradientColor3").set(r3, g3, b3, a3f);
                    shader.getUniform("GradientColor4").set(r4, g4, b4, a4f);
                    shader.getUniform("BorderColor").set(0.1f, 0.1f, 0.12f);
                } catch (Throwable t) {
                    shader = null;
                }
            }
            if (shader == null) {
                RenderSystem.setShader(ShaderProgramKeys.POSITION_COLOR);
            }
            BufferBuilder buffer = TESSELLATOR.begin(VertexFormat.DrawMode.QUADS, VertexFormats.POSITION_COLOR);
            int vertColor = shader != null ? (255 << 24) | 0xFFFFFF : c1;
            DRAW_ENGINE.quad(matrix4f, buffer, qx, qy, qw, qh, vertColor);
            BufferRenderer.drawWithGlobalProgram(buffer.end());
            RenderSystem.enableDepthTest();
            RenderSystem.disableBlend();
            if (shaderColor.length > 3)
                RenderSystem.setShaderColor(shaderColor[0], shaderColor[1], shaderColor[2], shaderColor[3]);
            if (shader != null) return true;
        } catch (Throwable t) {
            RenderSystem.enableDepthTest();
            RenderSystem.disableBlend();
        }
        try {
            drawRoundRectFallback(matrix4f, x, y, w, h, radius, c1, c2, c3, c4);
            return true;
        } catch (Throwable t) {
            RenderSystem.enableDepthTest();
            RenderSystem.disableBlend();
            return false;
        }
    }

    private static void drawRoundRectFallback(Matrix4f matrix4f, float x, float y, float w, float h, float radius,
            int c1, int c2, int c3, int c4) {
        float r = Math.min(radius, Math.min(w, h) * 0.5f);
        if (r <= 0f) {
            drawRectGradient(matrix4f, x, y, w, h, c1, c2, c3, c4);
            return;
        }
        RenderSystem.setShader(ShaderProgramKeys.POSITION_COLOR);
        RenderSystem.enableBlend();
        RenderSystem.defaultBlendFunc();
        RenderSystem.disableDepthTest();
        int slices = 8;
        for (int i = 0; i < slices; i++) {
            float dy0 = i * r / slices;
            float dy1 = (i + 1) * r / slices;
            float stripY = y + dy0;
            float stripH = dy1 - dy0;
            float dist0 = r - dy0;
            float dist1 = r - dy1;
            float width = r - (float) Math.sqrt(Math.max(0, r * r - dist1 * dist1));
            if (width > 0.01f)
                drawRect(matrix4f, x, stripY, width, stripH, c1);
        }
        for (int i = 0; i < slices; i++) {
            float dy0 = i * r / slices;
            float dy1 = (i + 1) * r / slices;
            float stripY = y + h - dy1;
            float stripH = dy1 - dy0;
            float dist1 = r - dy0;
            float width = r - (float) Math.sqrt(Math.max(0, r * r - dist1 * dist1));
            if (width > 0.01f)
                drawRect(matrix4f, x, stripY, width, stripH, c3);
        }
        for (int i = 0; i < slices; i++) {
            float dy0 = i * r / slices;
            float dy1 = (i + 1) * r / slices;
            float stripY = y + dy0;
            float stripH = dy1 - dy0;
            float dist0 = r - dy0;
            float dist1 = r - dy1;
            float width = r - (float) Math.sqrt(Math.max(0, r * r - dist1 * dist1));
            if (width > 0.01f)
                drawRect(matrix4f, x + w - width, stripY, width, stripH, c2);
        }
        for (int i = 0; i < slices; i++) {
            float dy0 = i * r / slices;
            float dy1 = (i + 1) * r / slices;
            float stripY = y + h - dy1;
            float stripH = dy1 - dy0;
            float dist1 = r - dy0;
            float width = r - (float) Math.sqrt(Math.max(0, r * r - dist1 * dist1));
            if (width > 0.01f)
                drawRect(matrix4f, x + w - width, stripY, width, stripH, c4);
        }
        drawRectGradient(matrix4f, x + r, y, w - 2 * r, r, c1, c2, c1, c2);
        drawRectGradient(matrix4f, x + r, y + h - r, w - 2 * r, r, c3, c4, c3, c4);
        drawRectGradient(matrix4f, x, y + r, r, h - 2 * r, c1, c1, c3, c3);
        drawRectGradient(matrix4f, x + w - r, y + r, r, h - 2 * r, c2, c2, c4, c4);
        drawRectGradient(matrix4f, x + r, y + r, w - 2 * r, h - 2 * r, c1, c2, c3, c4);
        RenderSystem.enableDepthTest();
        RenderSystem.disableBlend();
    }

    public static void drawRoundRectWithBorder(Matrix4f matrix4f, float x, float y, float w, float h, float radius, int fillColor, int borderColor) {
        drawRoundRect(matrix4f, x, y, w, h, radius, fillColor);
        drawRoundRectBorder(matrix4f, x, y, w, h, radius, borderColor);
    }

    public static void drawRoundRectBorder(Matrix4f matrix4f, float x, float y, float w, float h, float radius, int borderColor) {
        float t = 1f;
        if (radius > t) {
            drawRect(matrix4f, x + radius, y, w - radius * 2f, t, borderColor);
            drawRect(matrix4f, x + radius, y + h - t, w - radius * 2f, t, borderColor);
            drawRect(matrix4f, x, y + radius, t, h - radius * 2f, borderColor);
            drawRect(matrix4f, x + w - t, y + radius, t, h - radius * 2f, borderColor);
        } else {
            drawRect(matrix4f, x, y, w, t, borderColor);
            drawRect(matrix4f, x, y + h - t, w, t, borderColor);
            drawRect(matrix4f, x, y, t, h, borderColor);
            drawRect(matrix4f, x + w - t, y, t, h, borderColor);
        }
    }
}

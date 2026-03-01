package render.kanary.shape.implement;

import com.mojang.blaze3d.systems.RenderSystem;
import net.minecraft.client.MinecraftClient;
import net.minecraft.client.gl.Defines;
import net.minecraft.client.gl.ShaderProgram;
import net.minecraft.client.gl.ShaderProgramKey;
import net.minecraft.client.render.BufferBuilder;
import net.minecraft.client.render.BufferRenderer;
import net.minecraft.client.render.Tessellator;
import net.minecraft.client.render.VertexFormat;
import net.minecraft.client.render.VertexFormats;
import net.minecraft.util.Identifier;
import org.joml.Matrix4f;
import org.joml.Vector3f;
import org.joml.Vector4f;
import render.kanary.DrawEngine;
import render.kanary.DrawEngineImpl;
import render.kanary.KanaryColorUtil;
import render.kanary.shape.Shape;
import render.kanary.shape.ShapeProperties;

public class RoundRectangle implements Shape {

    private static final DrawEngine DRAW_ENGINE = new DrawEngineImpl();
    private static final Tessellator TESSELLATOR = Tessellator.getInstance();
    private static final ShaderProgramKey SHADER_KEY = new ShaderProgramKey(
            Identifier.of("kanary", "core/round"), VertexFormats.POSITION, Defines.EMPTY);

    @Override
    public void render(ShapeProperties shape) {
        var mc = MinecraftClient.getInstance();
        var window = mc.getWindow();
        float scale = (float) window.getScaleFactor();
        float alpha = RenderSystem.getShaderColor().length > 3 ? RenderSystem.getShaderColor()[3] : 1f;

        Matrix4f matrix4f = shape.getMatrix().peek().getPositionMatrix();
        Vector3f pos = matrix4f.transformPosition(shape.getX(), shape.getY(), 0, new Vector3f()).mul(scale);
        Vector3f size = matrix4f.getScale(new Vector3f()).mul(scale);
        Vector4f round = shape.getRound().mul(size.y);
        float softness = shape.getSoftness();
        float thickness = shape.getThickness();
        float width = shape.getWidth() * size.x;
        float height = shape.getHeight() * size.y;

        RenderSystem.enableBlend();
        RenderSystem.defaultBlendFunc();
        RenderSystem.enableDepthTest();
        RenderSystem.enableCull();

        BufferBuilder buffer = TESSELLATOR.begin(VertexFormat.DrawMode.QUADS, VertexFormats.POSITION);
        DRAW_ENGINE.quad(matrix4f, buffer,
                shape.getX() - softness / 2, shape.getY() - softness / 2,
                shape.getWidth() + softness, shape.getHeight() + softness);

        ShaderProgram shader = RenderSystem.setShader(SHADER_KEY);
        if (shader != null) {
            int c1 = shape.getColor().x, c2 = shape.getColor().y, c3 = shape.getColor().z, c4 = shape.getColor().w;
            int oc = shape.getOutlineColor();
            shader.getUniformOrDefault("size").set(width, height);
            shader.getUniformOrDefault("location").set(pos.x, window.getHeight() - height - pos.y);
            shader.getUniformOrDefault("radius").set(round);
            shader.getUniformOrDefault("softness").set(softness);
            shader.getUniformOrDefault("thickness").set(thickness);
            shader.getUniformOrDefault("color1").set(KanaryColorUtil.redf(c1), KanaryColorUtil.greenf(c1), KanaryColorUtil.bluef(c1), KanaryColorUtil.alphaf(KanaryColorUtil.multAlpha(c1, alpha)));
            shader.getUniformOrDefault("color2").set(KanaryColorUtil.redf(c2), KanaryColorUtil.greenf(c2), KanaryColorUtil.bluef(c2), KanaryColorUtil.alphaf(KanaryColorUtil.multAlpha(c2, alpha)));
            shader.getUniformOrDefault("color3").set(KanaryColorUtil.redf(c3), KanaryColorUtil.greenf(c3), KanaryColorUtil.bluef(c3), KanaryColorUtil.alphaf(KanaryColorUtil.multAlpha(c3, alpha)));
            shader.getUniformOrDefault("color4").set(KanaryColorUtil.redf(c4), KanaryColorUtil.greenf(c4), KanaryColorUtil.bluef(c4), KanaryColorUtil.alphaf(KanaryColorUtil.multAlpha(c4, alpha)));
            shader.getUniformOrDefault("outlineColor").set(KanaryColorUtil.redf(oc), KanaryColorUtil.greenf(oc), KanaryColorUtil.bluef(oc), KanaryColorUtil.alphaf(KanaryColorUtil.multAlpha(oc, alpha)));
        }

        BufferRenderer.drawWithGlobalProgram(buffer.end());
        RenderSystem.disableBlend();
    }
}

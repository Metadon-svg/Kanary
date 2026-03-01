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

public class Arc implements Shape {

    private static final DrawEngine DRAW_ENGINE = new DrawEngineImpl();
    private static final Tessellator TESSELLATOR = Tessellator.getInstance();
    private static final ShaderProgramKey SHADER_KEY = new ShaderProgramKey(
            Identifier.of("kanary", "core/arc"), VertexFormats.POSITION, Defines.EMPTY);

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

        float width = shape.getWidth() * size.x;
        float height = shape.getHeight() * size.y;

        RenderSystem.enableBlend();
        RenderSystem.defaultBlendFunc();
        RenderSystem.enableDepthTest();
        RenderSystem.enableCull();

        BufferBuilder buffer = TESSELLATOR.begin(VertexFormat.DrawMode.QUADS, VertexFormats.POSITION);
        DRAW_ENGINE.quad(matrix4f, buffer, shape.getX(), shape.getY(), shape.getWidth(), shape.getHeight());

        ShaderProgram shader = RenderSystem.setShader(SHADER_KEY);
        if (shader != null) {
            int cx = shape.getColor().x;
            int cy = shape.getColor().y;
            shader.getUniformOrDefault("size").set(width, height);
            shader.getUniformOrDefault("location").set(pos.x, window.getHeight() - height - pos.y);
            shader.getUniformOrDefault("radius").set(round.x);
            shader.getUniformOrDefault("thickness").set(shape.getThickness());
            shader.getUniformOrDefault("start").set(shape.getStart());
            shader.getUniformOrDefault("end").set(shape.getEnd());
            shader.getUniformOrDefault("color1").set(
                    KanaryColorUtil.redf(cx), KanaryColorUtil.greenf(cx), KanaryColorUtil.bluef(cx),
                    KanaryColorUtil.alphaf(KanaryColorUtil.multAlpha(cx, alpha)));
            shader.getUniformOrDefault("color2").set(
                    KanaryColorUtil.redf(cy), KanaryColorUtil.greenf(cy), KanaryColorUtil.bluef(cy),
                    KanaryColorUtil.alphaf(KanaryColorUtil.multAlpha(cy, alpha)));
        }

        BufferRenderer.drawWithGlobalProgram(buffer.end());
        RenderSystem.disableBlend();
    }
}

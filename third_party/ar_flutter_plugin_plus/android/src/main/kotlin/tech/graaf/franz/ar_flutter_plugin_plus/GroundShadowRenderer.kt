package tech.graaf.franz.ar_flutter_plugin_plus

import android.opengl.GLES20
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.FloatBuffer

/**
 * Draws a soft contact shadow disc under every placed model so it reads as
 * resting on the real surface instead of floating above the camera feed.
 */
internal class GroundShadowRenderer {
    private var program = 0
    private var positionHandle = 0
    private var modelHandle = 0
    private var viewHandle = 0
    private var projHandle = 0
    private var colorHandle = 0
    private var quad: FloatBuffer? = null

    fun initialize() {
        program = createProgram(VERTEX_SHADER, FRAGMENT_SHADER)
        positionHandle = GLES20.glGetAttribLocation(program, "a_Pos")
        modelHandle = GLES20.glGetUniformLocation(program, "u_Model")
        viewHandle = GLES20.glGetUniformLocation(program, "u_View")
        projHandle = GLES20.glGetUniformLocation(program, "u_Proj")
        colorHandle = GLES20.glGetUniformLocation(program, "u_Color")

        val data = floatArrayOf(-1f, -1f, 1f, -1f, 1f, 1f, -1f, 1f)
        val buffer = ByteBuffer.allocateDirect(data.size * 4)
        buffer.order(ByteOrder.nativeOrder())
        val floats = buffer.asFloatBuffer()
        floats.put(data)
        floats.position(0)
        quad = floats
    }

    fun draw(
        matrices: Collection<FloatArray>,
        viewMatrix: FloatArray,
        projectionMatrix: FloatArray,
    ) {
        val quad = quad ?: return
        if (program == 0 || matrices.isEmpty()) return

        GLES20.glUseProgram(program)
        GLES20.glEnable(GLES20.GL_BLEND)
        GLES20.glBlendFunc(GLES20.GL_SRC_ALPHA, GLES20.GL_ONE_MINUS_SRC_ALPHA)
        GLES20.glDisable(GLES20.GL_CULL_FACE)
        GLES20.glUniformMatrix4fv(viewHandle, 1, false, viewMatrix, 0)
        GLES20.glUniformMatrix4fv(projHandle, 1, false, projectionMatrix, 0)
        GLES20.glUniform4f(colorHandle, 0.0f, 0.0f, 0.0f, 0.32f)
        GLES20.glEnableVertexAttribArray(positionHandle)
        GLES20.glVertexAttribPointer(positionHandle, 2, GLES20.GL_FLOAT, false, 2 * 4, quad)

        for (matrix in matrices) {
            GLES20.glUniformMatrix4fv(modelHandle, 1, false, matrix, 0)
            GLES20.glDrawArrays(GLES20.GL_TRIANGLE_FAN, 0, 4)
        }

        GLES20.glDisableVertexAttribArray(positionHandle)
        GLES20.glDisable(GLES20.GL_BLEND)
    }

    private fun createProgram(vertexShaderCode: String, fragmentShaderCode: String): Int {
        val vertexShader = loadShader(GLES20.GL_VERTEX_SHADER, vertexShaderCode)
        val fragmentShader = loadShader(GLES20.GL_FRAGMENT_SHADER, fragmentShaderCode)
        val program = GLES20.glCreateProgram()
        GLES20.glAttachShader(program, vertexShader)
        GLES20.glAttachShader(program, fragmentShader)
        GLES20.glLinkProgram(program)
        return program
    }

    private fun loadShader(type: Int, code: String): Int {
        val shader = GLES20.glCreateShader(type)
        GLES20.glShaderSource(shader, code)
        GLES20.glCompileShader(shader)
        return shader
    }

    companion object {
        private const val VERTEX_SHADER = """
            uniform mat4 u_Model;
            uniform mat4 u_View;
            uniform mat4 u_Proj;
            attribute vec2 a_Pos;
            varying vec2 v_Uv;
            void main() {
                v_Uv = a_Pos;
                gl_Position = u_Proj * u_View * u_Model * vec4(a_Pos.x, 0.0, a_Pos.y, 1.0);
            }
        """

        private const val FRAGMENT_SHADER = """
            precision mediump float;
            uniform vec4 u_Color;
            varying vec2 v_Uv;
            void main() {
                float d = length(v_Uv);
                float falloff = 1.0 - smoothstep(0.20, 1.0, d);
                float alpha = u_Color.a * falloff * falloff;
                gl_FragColor = vec4(u_Color.rgb, alpha);
            }
        """
    }
}

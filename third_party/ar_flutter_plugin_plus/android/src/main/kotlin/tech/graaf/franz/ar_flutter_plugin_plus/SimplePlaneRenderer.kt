package tech.graaf.franz.ar_flutter_plugin_plus

import android.opengl.GLES20
import android.opengl.Matrix
import com.google.ar.core.Plane
import com.google.ar.core.TrackingState
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.FloatBuffer

/**
 * Draws detected planes as a soft, animated scanned surface.
 *
 * Vertices are interleaved as position (x, y, z) plus a normalized edge factor
 * so the interior stays visible while the boundary fades out. The vertex buffer
 * is reused across frames to avoid per-frame allocations.
 */
internal class SimplePlaneRenderer {
    var planeAlpha: Float = 0.6f
    var planeRange: Float = 5.0f

    private var program = 0
    private var positionHandle = 0
    private var edgeHandle = 0
    private var modelHandle = 0
    private var viewHandle = 0
    private var projHandle = 0
    private var colorHandle = 0
    private var timeHandle = 0
    private var rangeHandle = 0
    private var cameraHandle = 0

    private var vertices = FloatArray(0)
    private var vertexBuffer: FloatBuffer? = null
    private var vertexBufferFloats = 0
    private val viewInverse = FloatArray(16)

    fun initialize() {
        program = createProgram(VERTEX_SHADER, FRAGMENT_SHADER)
        positionHandle = GLES20.glGetAttribLocation(program, "a_Position")
        edgeHandle = GLES20.glGetAttribLocation(program, "a_Edge")
        modelHandle = GLES20.glGetUniformLocation(program, "u_Model")
        viewHandle = GLES20.glGetUniformLocation(program, "u_View")
        projHandle = GLES20.glGetUniformLocation(program, "u_Proj")
        colorHandle = GLES20.glGetUniformLocation(program, "u_Color")
        timeHandle = GLES20.glGetUniformLocation(program, "u_Time")
        rangeHandle = GLES20.glGetUniformLocation(program, "u_Range")
        cameraHandle = GLES20.glGetUniformLocation(program, "u_CameraPos")
    }

    fun draw(
        planes: Iterable<Plane>,
        viewMatrix: FloatArray,
        projectionMatrix: FloatArray,
        elapsedSeconds: Float,
    ) {
        if (program == 0) return
        GLES20.glUseProgram(program)
        GLES20.glEnable(GLES20.GL_BLEND)
        GLES20.glBlendFunc(GLES20.GL_SRC_ALPHA, GLES20.GL_ONE_MINUS_SRC_ALPHA)
        GLES20.glDisable(GLES20.GL_CULL_FACE)

        GLES20.glUniformMatrix4fv(viewHandle, 1, false, viewMatrix, 0)
        GLES20.glUniformMatrix4fv(projHandle, 1, false, projectionMatrix, 0)
        GLES20.glUniform1f(timeHandle, elapsedSeconds)
        GLES20.glUniform1f(rangeHandle, planeRange)
        Matrix.invertM(viewInverse, 0, viewMatrix, 0)
        GLES20.glUniform3f(cameraHandle, viewInverse[12], viewInverse[13], viewInverse[14])

        val modelMatrix = FloatArray(16)
        for (plane in planes) {
            if (plane.trackingState != TrackingState.TRACKING) continue
            if (plane.subsumedBy != null) continue

            val polygon = plane.polygon ?: continue
            val pointCount = polygon.remaining() / 2
            if (pointCount < 3) continue

            val requiredFloats = (pointCount + 1) * VERTEX_STRIDE
            if (requiredFloats > vertices.size) {
                vertices = FloatArray(requiredFloats)
            }
            fillVertices(polygon, pointCount)

            val buffer = ensureVertexBuffer(requiredFloats) ?: continue
            buffer.clear()
            buffer.put(vertices, 0, requiredFloats)
            buffer.position(0)

            plane.centerPose.toMatrix(modelMatrix, 0)

            GLES20.glUniformMatrix4fv(modelHandle, 1, false, modelMatrix, 0)
            GLES20.glUniform4f(colorHandle, 0.16f, 0.62f, 1.0f, planeAlpha)

            GLES20.glEnableVertexAttribArray(positionHandle)
            GLES20.glVertexAttribPointer(
                positionHandle,
                3,
                GLES20.GL_FLOAT,
                false,
                VERTEX_STRIDE * 4,
                buffer,
            )
            GLES20.glEnableVertexAttribArray(edgeHandle)
            buffer.position(3)
            GLES20.glVertexAttribPointer(
                edgeHandle,
                1,
                GLES20.GL_FLOAT,
                false,
                VERTEX_STRIDE * 4,
                buffer,
            )
            buffer.position(0)

            GLES20.glDrawArrays(GLES20.GL_TRIANGLE_FAN, 0, pointCount + 1)

            GLES20.glDisableVertexAttribArray(positionHandle)
            GLES20.glDisableVertexAttribArray(edgeHandle)
        }

        GLES20.glDisable(GLES20.GL_BLEND)
    }

    private fun fillVertices(polygon: FloatBuffer, pointCount: Int) {
        // The first vertex is the plane center; edge factor 0 marks the interior.
        var index = 0
        vertices[index++] = 0f
        vertices[index++] = 0.002f
        vertices[index++] = 0f
        vertices[index++] = 0f
        while (polygon.hasRemaining()) {
            val x = polygon.get()
            val z = polygon.get()
            vertices[index++] = x
            vertices[index++] = 0.002f
            vertices[index++] = z
            vertices[index++] = 1f
        }
        polygon.rewind()
    }

    private fun ensureVertexBuffer(requiredFloats: Int): FloatBuffer? {
        val existing = vertexBuffer
        if (existing != null && vertexBufferFloats >= requiredFloats) {
            return existing
        }
        val capacity = maxOf(requiredFloats, vertexBufferFloats * 2)
        val byteBuffer = ByteBuffer.allocateDirect(capacity * 4)
        byteBuffer.order(ByteOrder.nativeOrder())
        val buffer = byteBuffer.asFloatBuffer()
        vertexBuffer = buffer
        vertexBufferFloats = capacity
        return buffer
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
        private const val VERTEX_STRIDE = 4

        private const val VERTEX_SHADER = """
            uniform mat4 u_Model;
            uniform mat4 u_View;
            uniform mat4 u_Proj;
            attribute vec3 a_Position;
            attribute float a_Edge;
            varying vec3 v_Pos;
            varying vec3 v_World;
            varying float v_Edge;
            void main() {
                v_Pos = a_Position;
                v_World = (u_Model * vec4(a_Position, 1.0)).xyz;
                v_Edge = a_Edge;
                gl_Position = u_Proj * u_View * vec4(v_World, 1.0);
            }
        """

        private const val FRAGMENT_SHADER = """
            precision mediump float;
            uniform vec4 u_Color;
            uniform float u_Time;
            uniform float u_Range;
            uniform vec3 u_CameraPos;
            varying vec3 v_Pos;
            varying vec3 v_World;
            varying float v_Edge;
            void main() {
                float softEdge = 1.0 - smoothstep(0.80, 1.0, v_Edge);
                float d = length(v_Pos.xz);

                vec2 cell = abs(fract(v_Pos.xz * 4.0) - 0.5);
                float grid = smoothstep(0.44, 0.5, min(cell.x, cell.y));

                float sweep = fract(u_Time * 0.30);
                float ringRadius = sweep * 2.4;
                float ring = 1.0 - smoothstep(0.0, 0.06, abs(d - ringRadius));

                float rangeFade = 1.0;
                if (u_Range > 0.0) {
                    float camDistance = distance(v_World, u_CameraPos);
                    rangeFade = 1.0 - smoothstep(u_Range * 0.65, u_Range, camDistance);
                }

                float alpha = u_Color.a * softEdge * rangeFade *
                    (0.45 + 0.30 * grid + 0.50 * ring);
                alpha = clamp(alpha, 0.0, 1.0);

                vec3 tint = mix(u_Color.rgb, vec3(1.0), ring * 0.45);
                gl_FragColor = vec4(tint, alpha);
            }
        """
    }
}

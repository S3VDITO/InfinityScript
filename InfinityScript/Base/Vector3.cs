namespace InfinityScript
{
    using System;
    using System.Runtime.InteropServices;

    /// <summary>
    /// Three-component float vector matching the engine's native vec3 memory
    /// layout (<see cref="StructLayoutAttribute"/> is part of the interop
    /// contract — the engine writes into this struct directly), with the usual
    /// arithmetic and helper operations.
    /// </summary>
    [StructLayout(LayoutKind.Sequential)]
    public struct Vector3 : IEquatable<Vector3>
    {
        /// <summary>A vector with all components set to zero.</summary>
        public static readonly Vector3 Zero = new Vector3(0.0f, 0.0f, 0.0f);

        public float X;
        public float Y;
        public float Z;

        // Used only from helpers like RandomXY/Around. The server runs its whole
        // game loop on one thread, so a shared instance is safe here.
        private static Random _random = new Random();

        public Vector3(float x, float y, float z)
        {
            X = x;
            Y = y;
            Z = z;
        }

        public static Vector3 operator -(Vector3 left, Vector3 right) =>
            new Vector3(left.X - right.X, left.Y - right.Y, left.Z - right.Z);

        public static Vector3 operator -(Vector3 left, float right) =>
            new Vector3(left.X - right, left.Y - right, left.Z - right);

        public static Vector3 operator +(Vector3 left, Vector3 right) =>
            new Vector3(left.X + right.X, left.Y + right.Y, left.Z + right.Z);

        public static Vector3 operator +(Vector3 left, float right) =>
            new Vector3(left.X + right, left.Y + right, left.Z + right);

        public static Vector3 operator *(Vector3 left, Vector3 right) =>
            new Vector3(left.X * right.X, left.Y * right.Y, left.Z * right.Z);

        public static Vector3 operator *(Vector3 left, float right) =>
            new Vector3(left.X * right, left.Y * right, left.Z * right);

        public static Vector3 operator /(Vector3 left, Vector3 right) =>
            new Vector3(left.X / right.X, left.Y / right.Y, left.Z / right.Z);

        public static Vector3 operator /(Vector3 left, float right) =>
            new Vector3(left.X / right, left.Y / right, left.Z / right);

        public static bool operator ==(Vector3 left, Vector3 right) =>
            left.Equals(right);

        public static bool operator !=(Vector3 left, Vector3 right) =>
            !left.Equals(right);

        /// <summary>
        /// Random unit-length vector lying in the XY plane, suitable for
        /// random directions around an entity.
        /// </summary>
        public static Vector3 RandomXY()
        {
            var vector = new Vector3((float)(_random.NextDouble() - 0.5), (float)(_random.NextDouble() - 0.5), 0.0f);
            vector.Normalize();
            return vector;
        }

        /// <summary>Distance to another point, ignoring the Z (height) component.</summary>
        public float DistanceTo2D(Vector3 point) =>
            new Vector3(X - point.X, Y - point.Y, 0.0f).Length();

        /// <summary>Euclidean distance to another point.</summary>
        public float DistanceTo(Vector3 other) =>
            (other - this).Length();

        /// <summary>Euclidean length of the vector.</summary>
        public float Length() =>
            (float)Math.Sqrt((X * X) + (Y * Y) + (Z * Z));

        /// <summary>A point <paramref name="distance"/> units away in a random XY direction.</summary>
        public Vector3 Around(float distance) =>
            this + (RandomXY() * distance);

        /// <summary>
        /// Scales the vector to unit length. Leaves it unchanged when the
        /// length is zero (normalizing a zero vector would produce NaNs).
        /// </summary>
        public void Normalize()
        {
            float length = Length();
            if (length <= 0.0)
            {
                return;
            }

            float scale = 1f / length;

            X *= scale;
            Y *= scale;
            Z *= scale;
        }

        public override bool Equals(object obj) =>
            obj is Vector3 vector && Equals(vector);

        public bool Equals(Vector3 other) =>
            (X == other.X) && (Y == other.Y) && (Z == other.Z);

        public override string ToString() => $"({X}, {Y}, {Z})";

        public override int GetHashCode() => (int)X ^ (int)Y ^ (int)Z;
    }
}

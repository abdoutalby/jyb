import { Navigate } from "react-router-dom";
import { useAuth } from "@/contexts/AuthContext";

/** Redirects authenticated users to their role's home; sends others to /login. */
export default function Index() {
  const { user, loading } = useAuth();
  if (loading) {
    return (
      <div className="flex min-h-screen items-center justify-center">
        <div className="h-8 w-8 animate-spin rounded-full border-2 border-primary border-t-transparent" />
      </div>
    );
  }
  if (!user) return <Navigate to="/login" replace />;
  if (user.role === "ADMIN" || user.role === "SUPER_ADMIN") return <Navigate to="/admin" replace />;
  if (user.role === "RESTAURANT_OWNER") return <Navigate to="/owner" replace />;
  // Customers / drivers — not in this build's UI scope
  return <Navigate to="/unsupported" replace />;
}

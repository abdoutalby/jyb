import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { BrowserRouter, Route, Routes } from "react-router-dom";
import { Toaster as Sonner } from "@/components/ui/sonner";
import { Toaster } from "@/components/ui/toaster";
import { TooltipProvider } from "@/components/ui/tooltip";
import { AuthProvider } from "@/contexts/AuthContext";
import { RequireAuth } from "@/components/RequireAuth";
import AppLayout from "@/components/AppLayout";

import Index from "./pages/Index";
import Login from "./pages/Login";
import Register from "./pages/Register";
import UnsupportedRole from "./pages/UnsupportedRole";
import NotFound from "./pages/NotFound";

import AdminDashboard from "./pages/admin/AdminDashboard";
import AdminUsers from "./pages/admin/AdminUsers";
import AdminRestaurants from "./pages/admin/AdminRestaurants";
import AdminOrders from "./pages/admin/AdminOrders";

import OwnerRestaurants from "./pages/owner/OwnerRestaurants";
import OwnerMenu from "./pages/owner/OwnerMenu";
import OwnerOrders from "./pages/owner/OwnerOrders";

const queryClient = new QueryClient({
  defaultOptions: {
    queries: { retry: 1, refetchOnWindowFocus: false },
  },
});

const App = () => (
  <QueryClientProvider client={queryClient}>
    <TooltipProvider>
      <Toaster />
      <Sonner />
      <BrowserRouter>
        <AuthProvider>
          <Routes>
            <Route path="/login" element={<Login />} />
            <Route path="/register" element={<Register />} />
            <Route path="/unsupported" element={<RequireAuth><UnsupportedRole /></RequireAuth>} />
            <Route path="/" element={<Index />} />

            <Route element={<RequireAuth roles={["ADMIN", "SUPER_ADMIN"]}><AppLayout /></RequireAuth>}>
              <Route path="/admin" element={<AdminDashboard />} />
              <Route path="/admin/users" element={<AdminUsers />} />
              <Route path="/admin/restaurants" element={<AdminRestaurants />} />
              <Route path="/admin/orders" element={<AdminOrders />} />
            </Route>

            <Route element={<RequireAuth roles={["RESTAURANT_OWNER"]}><AppLayout /></RequireAuth>}>
              <Route path="/owner" element={<OwnerRestaurants />} />
              <Route path="/owner/menu" element={<OwnerMenu />} />
              <Route path="/owner/orders" element={<OwnerOrders />} />
            </Route>

            <Route path="*" element={<NotFound />} />
          </Routes>
        </AuthProvider>
      </BrowserRouter>
    </TooltipProvider>
  </QueryClientProvider>
);

export default App;

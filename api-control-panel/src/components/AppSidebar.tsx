import { NavLink, useLocation } from "react-router-dom";
import {
  LayoutDashboard, Users, Store, ClipboardList, UtensilsCrossed, BookOpen, LogOut, ChefHat,
} from "lucide-react";
import {
  Sidebar, SidebarContent, SidebarGroup, SidebarGroupContent, SidebarGroupLabel,
  SidebarMenu, SidebarMenuButton, SidebarMenuItem, SidebarHeader, SidebarFooter,
  useSidebar,
} from "@/components/ui/sidebar";
import { useAuth } from "@/contexts/AuthContext";
import type { UserRole } from "@/lib/api-types";
import { cn } from "@/lib/utils";

interface NavItem {
  title: string;
  url: string;
  icon: React.ComponentType<{ className?: string }>;
  roles: UserRole[];
}

const adminItems: NavItem[] = [
  { title: "Dashboard", url: "/admin", icon: LayoutDashboard, roles: ["ADMIN", "SUPER_ADMIN"] },
  { title: "Users", url: "/admin/users", icon: Users, roles: ["ADMIN", "SUPER_ADMIN"] },
  { title: "Restaurants", url: "/admin/restaurants", icon: Store, roles: ["ADMIN", "SUPER_ADMIN"] },
  { title: "Orders", url: "/admin/orders", icon: ClipboardList, roles: ["ADMIN", "SUPER_ADMIN"] },
];

const ownerItems: NavItem[] = [
  { title: "My Restaurants", url: "/owner", icon: Store, roles: ["RESTAURANT_OWNER"] },
  { title: "Menu", url: "/owner/menu", icon: BookOpen, roles: ["RESTAURANT_OWNER"] },
  { title: "Orders", url: "/owner/orders", icon: UtensilsCrossed, roles: ["RESTAURANT_OWNER"] },
];

export function AppSidebar() {
  const { state } = useSidebar();
  const collapsed = state === "collapsed";
  const { user, logout } = useAuth();
  const { pathname } = useLocation();

  if (!user) return null;

  const isAdmin = user.role === "ADMIN" || user.role === "SUPER_ADMIN";
  const isOwner = user.role === "RESTAURANT_OWNER";

  const renderGroup = (label: string, items: NavItem[]) => (
    <SidebarGroup>
      {!collapsed && <SidebarGroupLabel>{label}</SidebarGroupLabel>}
      <SidebarGroupContent>
        <SidebarMenu>
          {items.map(item => {
            const active = pathname === item.url || pathname.startsWith(item.url + "/");
            return (
              <SidebarMenuItem key={item.url}>
                <SidebarMenuButton asChild isActive={active}>
                  <NavLink to={item.url} end className="flex items-center gap-3">
                    <item.icon className={cn("h-4 w-4 shrink-0", active && "text-primary")} />
                    {!collapsed && <span>{item.title}</span>}
                  </NavLink>
                </SidebarMenuButton>
              </SidebarMenuItem>
            );
          })}
        </SidebarMenu>
      </SidebarGroupContent>
    </SidebarGroup>
  );

  return (
    <Sidebar collapsible="icon">
      <SidebarHeader className="border-b border-sidebar-border">
        <div className="flex items-center gap-2 px-2 py-2">
          <div className="flex h-8 w-8 items-center justify-center rounded-md bg-primary">
            <ChefHat className="h-5 w-5 text-primary-foreground" />
          </div>
          {!collapsed && (
            <div className="flex flex-col leading-tight">
              <span className="text-sm font-semibold">JYB</span>
              <span className="text-[10px] uppercase tracking-wider text-muted-foreground">
                Food Delivery
              </span>
            </div>
          )}
        </div>
      </SidebarHeader>

      <SidebarContent>
        {isAdmin && renderGroup("Administration", adminItems)}
        {isOwner && renderGroup("Restaurant", ownerItems)}
      </SidebarContent>

      <SidebarFooter className="border-t border-sidebar-border">
        <div className="px-2 py-2">
          {!collapsed && (
            <div className="mb-2 px-2">
              <p className="truncate text-sm font-medium">{user.fullName}</p>
              <p className="truncate text-xs text-muted-foreground">{user.email}</p>
            </div>
          )}
          <SidebarMenu>
            <SidebarMenuItem>
              <SidebarMenuButton onClick={() => logout()} className="text-destructive hover:text-destructive">
                <LogOut className="h-4 w-4" />
                {!collapsed && <span>Sign out</span>}
              </SidebarMenuButton>
            </SidebarMenuItem>
          </SidebarMenu>
        </div>
      </SidebarFooter>
    </Sidebar>
  );
}

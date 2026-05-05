import { Badge } from "@/components/ui/badge";
import type { OrderStatus, UserStatus } from "@/lib/api-types";
import { cn } from "@/lib/utils";

const orderStatusStyles: Record<OrderStatus, string> = {
  PENDING:    "bg-warning/15 text-warning border-warning/30",
  CONFIRMED:  "bg-info/15 text-info border-info/30",
  PREPARING:  "bg-info/15 text-info border-info/30",
  READY:      "bg-primary/15 text-primary border-primary/30",
  PICKED_UP:  "bg-primary/15 text-primary border-primary/30",
  DELIVERED:  "bg-success/15 text-success border-success/30",
  CANCELLED:  "bg-destructive/15 text-destructive border-destructive/30",
};

export function OrderStatusBadge({ status }: { status: OrderStatus }) {
  return (
    <Badge variant="outline" className={cn("font-medium", orderStatusStyles[status])}>
      {status.replace("_", " ")}
    </Badge>
  );
}

const userStatusStyles: Record<UserStatus, string> = {
  ACTIVE:    "bg-success/15 text-success border-success/30",
  INACTIVE:  "bg-muted text-muted-foreground border-border",
  SUSPENDED: "bg-destructive/15 text-destructive border-destructive/30",
};

export function UserStatusBadge({ status }: { status: UserStatus }) {
  return (
    <Badge variant="outline" className={cn("font-medium", userStatusStyles[status])}>
      {status}
    </Badge>
  );
}

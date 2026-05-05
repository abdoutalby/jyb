import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { adminApi } from "@/lib/api";
import { PageHeader } from "@/components/PageHeader";
import { UserStatusBadge } from "@/components/StatusBadges";
import { ErrorState, LoadingState, EmptyState } from "@/components/States";
import { PaginationBar } from "@/components/PaginationBar";
import { toast } from "sonner";
import type { UserRole } from "@/lib/api-types";

const ROLES: (UserRole | "ALL")[] = ["ALL", "ADMIN", "RESTAURANT_OWNER", "DELIVERY_DRIVER", "CUSTOMER", "SUPER_ADMIN"];

export default function AdminUsers() {
  const qc = useQueryClient();
  const [page, setPage] = useState(0);
  const [role, setRole] = useState<UserRole | "ALL">("ALL");

  const { data, isLoading, error, refetch } = useQuery({
    queryKey: ["admin", "users", page, role],
    queryFn: () => adminApi.listUsers({ page, size: 20, role: role === "ALL" ? undefined : role }),
  });

  const suspend = useMutation({
    mutationFn: (id: string) => adminApi.suspendUser(id),
    onSuccess: () => { toast.success("User suspended"); qc.invalidateQueries({ queryKey: ["admin", "users"] }); },
    onError: (e: Error) => toast.error(e.message),
  });
  const activate = useMutation({
    mutationFn: (id: string) => adminApi.activateUser(id),
    onSuccess: () => { toast.success("User activated"); qc.invalidateQueries({ queryKey: ["admin", "users"] }); },
    onError: (e: Error) => toast.error(e.message),
  });

  return (
    <div>
      <PageHeader
        title="Users"
        description="Manage platform user accounts"
        actions={
          <Select value={role} onValueChange={v => { setRole(v as UserRole | "ALL"); setPage(0); }}>
            <SelectTrigger className="w-48"><SelectValue /></SelectTrigger>
            <SelectContent>
              {ROLES.map(r => <SelectItem key={r} value={r}>{r === "ALL" ? "All roles" : r.replace("_", " ")}</SelectItem>)}
            </SelectContent>
          </Select>
        }
      />
      {isLoading && <LoadingState />}
      {error && <ErrorState error={error} onRetry={() => refetch()} />}
      {data && data.empty && <EmptyState title="No users found" />}
      {data && !data.empty && (
        <Card className="shadow-soft">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Name</TableHead>
                <TableHead>Email</TableHead>
                <TableHead>Role</TableHead>
                <TableHead>Status</TableHead>
                <TableHead className="text-right">Actions</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {data.content.map(u => (
                <TableRow key={u.id}>
                  <TableCell className="font-medium">{u.fullName}</TableCell>
                  <TableCell className="text-muted-foreground">{u.email}</TableCell>
                  <TableCell>{u.role.replace("_", " ")}</TableCell>
                  <TableCell><UserStatusBadge status={u.status} /></TableCell>
                  <TableCell className="text-right">
                    {u.status === "SUSPENDED" ? (
                      <Button size="sm" variant="outline" disabled={activate.isPending}
                        onClick={() => activate.mutate(u.id)}>Activate</Button>
                    ) : (
                      <Button size="sm" variant="outline" disabled={suspend.isPending}
                        className="text-destructive hover:text-destructive"
                        onClick={() => suspend.mutate(u.id)}>Suspend</Button>
                    )}
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </Card>
      )}
      <PaginationBar page={data} onChange={setPage} />
    </div>
  );
}

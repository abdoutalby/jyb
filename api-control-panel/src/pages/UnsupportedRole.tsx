import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { useAuth } from "@/contexts/AuthContext";
import { Info } from "lucide-react";

export default function UnsupportedRole() {
  const { user, logout } = useAuth();
  return (
    <div className="flex min-h-screen items-center justify-center p-4">
      <Card className="max-w-md p-8 text-center shadow-card">
        <Info className="mx-auto mb-3 h-8 w-8 text-info" />
        <h1 className="text-xl font-semibold">No UI for your role yet</h1>
        <p className="mt-2 text-sm text-muted-foreground">
          You're signed in as <span className="font-medium">{user?.role.replace("_", " ")}</span>.
          This frontend currently supports Admin and Restaurant Owner accounts.
        </p>
        <Button className="mt-6" variant="outline" onClick={() => logout()}>Sign out</Button>
      </Card>
    </div>
  );
}

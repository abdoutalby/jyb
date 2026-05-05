import { useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { ChefHat } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { authApi } from "@/lib/api";
import { tokenStore } from "@/lib/api-client";
import { useAuth } from "@/contexts/AuthContext";
import { ApiBaseUrlDialog } from "@/components/ApiBaseUrlDialog";
import { toast } from "sonner";
import type { VehicleType } from "@/lib/api-types";

interface BaseFields { email: string; password: string; fullName: string; phoneNumber: string; }

function CommonFields({ v, set }: { v: BaseFields; set: (p: Partial<BaseFields>) => void }) {
  return (
    <>
      <div className="space-y-2">
        <Label>Full name</Label>
        <Input required value={v.fullName} onChange={e => set({ fullName: e.target.value })} />
      </div>
      <div className="grid gap-4 sm:grid-cols-2">
        <div className="space-y-2">
          <Label>Email</Label>
          <Input type="email" required value={v.email} onChange={e => set({ email: e.target.value })} />
        </div>
        <div className="space-y-2">
          <Label>Phone</Label>
          <Input required value={v.phoneNumber} onChange={e => set({ phoneNumber: e.target.value })} />
        </div>
      </div>
      <div className="space-y-2">
        <Label>Password</Label>
        <Input type="password" required minLength={8} value={v.password} onChange={e => set({ password: e.target.value })} />
        <p className="text-xs text-muted-foreground">Minimum 8 characters.</p>
      </div>
    </>
  );
}

export default function RegisterPage() {
  const navigate = useNavigate();
  const { refreshUser } = useAuth();
  const [tab, setTab] = useState<"owner" | "customer" | "driver">("owner");
  const [submitting, setSubmitting] = useState(false);

  const [base, setBase] = useState<BaseFields>({ email: "", password: "", fullName: "", phoneNumber: "" });
  const [vehicleType, setVehicleType] = useState<VehicleType>("BIKE");
  const [licenseNumber, setLicenseNumber] = useState("");
  const [zone, setZone] = useState("");

  const setBaseP = (p: Partial<BaseFields>) => setBase(prev => ({ ...prev, ...p }));

  const onSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitting(true);
    try {
      const res =
        tab === "owner" ? await authApi.registerOwner(base) :
        tab === "customer" ? await authApi.registerCustomer(base) :
        await authApi.registerDriver({ ...base, vehicleType, licenseNumber, zone });
      tokenStore.set(res.accessToken, res.refreshToken);
      await refreshUser();
      toast.success("Account created");
      navigate("/", { replace: true });
    } catch (err) {
      toast.error(err instanceof Error ? err.message : "Registration failed");
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="flex min-h-screen flex-col bg-muted/30">
      <header className="flex items-center justify-between p-4">
        <div className="flex items-center gap-2">
          <div className="flex h-8 w-8 items-center justify-center rounded-md bg-primary">
            <ChefHat className="h-5 w-5 text-primary-foreground" />
          </div>
          <span className="font-semibold">JYB</span>
        </div>
        <ApiBaseUrlDialog />
      </header>
      <main className="flex flex-1 items-center justify-center p-4">
        <Card className="w-full max-w-xl shadow-card">
          <CardHeader className="space-y-2 text-center">
            <CardTitle className="text-2xl">Create your account</CardTitle>
            <CardDescription>Pick the role that fits you</CardDescription>
          </CardHeader>
          <CardContent>
            <Tabs value={tab} onValueChange={v => setTab(v as typeof tab)}>
              <TabsList className="grid w-full grid-cols-3">
                <TabsTrigger value="owner">Restaurant Owner</TabsTrigger>
                <TabsTrigger value="customer">Customer</TabsTrigger>
                <TabsTrigger value="driver">Driver</TabsTrigger>
              </TabsList>
              <form onSubmit={onSubmit} className="mt-6 space-y-4">
                <TabsContent value="owner" className="m-0 space-y-4"><CommonFields v={base} set={setBaseP} /></TabsContent>
                <TabsContent value="customer" className="m-0 space-y-4"><CommonFields v={base} set={setBaseP} /></TabsContent>
                <TabsContent value="driver" className="m-0 space-y-4">
                  <CommonFields v={base} set={setBaseP} />
                  <div className="grid gap-4 sm:grid-cols-3">
                    <div className="space-y-2">
                      <Label>Vehicle</Label>
                      <Select value={vehicleType} onValueChange={v => setVehicleType(v as VehicleType)}>
                        <SelectTrigger><SelectValue /></SelectTrigger>
                        <SelectContent>
                          <SelectItem value="BIKE">Bike</SelectItem>
                          <SelectItem value="MOTORCYCLE">Motorcycle</SelectItem>
                          <SelectItem value="CAR">Car</SelectItem>
                        </SelectContent>
                      </Select>
                    </div>
                    <div className="space-y-2">
                      <Label>License #</Label>
                      <Input value={licenseNumber} onChange={e => setLicenseNumber(e.target.value)} />
                    </div>
                    <div className="space-y-2">
                      <Label>Zone</Label>
                      <Input value={zone} onChange={e => setZone(e.target.value)} />
                    </div>
                  </div>
                </TabsContent>
                <Button type="submit" className="w-full" disabled={submitting}>
                  {submitting ? "Creating…" : "Create account"}
                </Button>
              </form>
            </Tabs>
            <p className="mt-6 text-center text-sm text-muted-foreground">
              Already have an account?{" "}
              <Link to="/login" className="font-medium text-primary hover:underline">Sign in</Link>
            </p>
          </CardContent>
        </Card>
      </main>
    </div>
  );
}

import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { AlertCircle } from "lucide-react";
import { Link } from "react-router-dom";
import { Button } from "@/components/ui/button";

export function NoActiveRestaurant() {
  return (
    <Card className="mx-auto max-w-md text-center shadow-soft">
      <CardHeader>
        <div className="mx-auto flex h-12 w-12 items-center justify-center rounded-full bg-warning/15">
          <AlertCircle className="h-6 w-6 text-warning" />
        </div>
        <CardTitle>No active restaurant</CardTitle>
        <CardDescription>
          Pick or create a restaurant first to manage its menu and orders.
        </CardDescription>
      </CardHeader>
      <CardContent>
        <Button asChild><Link to="/owner">Go to my restaurants</Link></Button>
      </CardContent>
    </Card>
  );
}

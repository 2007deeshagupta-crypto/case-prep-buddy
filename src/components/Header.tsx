"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";

export default function Header() {
  const router = useRouter();
  const [ready, setReady] = useState(false);
  const [signedIn, setSignedIn] = useState(false);
  const [name, setName] = useState<string | null>(null);

  useEffect(() => {
    const supabase = createClient();

    async function loadName(userId: string, email?: string) {
      const { data } = await supabase
        .from("profiles")
        .select("display_name")
        .eq("id", userId)
        .maybeSingle();
      setName(data?.display_name ?? email ?? "Account");
    }

    supabase.auth.getUser().then(({ data }) => {
      if (data.user) {
        setSignedIn(true);
        loadName(data.user.id, data.user.email);
      }
      setReady(true);
    });

    const { data: listener } = supabase.auth.onAuthStateChange((_event, session) => {
      if (session?.user) {
        const user = session.user;
        setSignedIn(true);
        setTimeout(() => loadName(user.id, user.email), 0);
      } else {
        setSignedIn(false);
        setName(null);
      }
    });

    return () => listener.subscription.unsubscribe();
  }, []);

  async function signOut() {
    const supabase = createClient();
    await supabase.auth.signOut();
    router.push("/");
    router.refresh();
  }

  return (
    <header className="border-b border-gray-200">
      <div className="mx-auto flex max-w-3xl items-center justify-between px-6 py-3">
        <nav className="flex items-center gap-4 text-sm">
          <Link href="/" className="font-semibold">
            Case Buddy
          </Link>
          <Link href="/learn" className="text-gray-600 hover:underline">
            Learn
          </Link>
        </nav>

        <div className="flex items-center gap-3 text-sm">
          {!ready ? null : signedIn ? (
            <>
              <span className="text-gray-600">{name}</span>
              <button
                onClick={signOut}
                className="rounded-lg border border-gray-300 px-3 py-1 text-gray-700"
              >
                Sign out
              </button>
            </>
          ) : (
            <>
              <Link href="/login" className="text-gray-600 hover:underline">
                Log in
              </Link>
              <Link href="/signup" className="rounded-lg bg-black px-3 py-1 text-white">
                Sign up
              </Link>
            </>
          )}
        </div>
      </div>
    </header>
  );
}
import {createBrowserClient,createServerClient} from '@supabase/ssr';
import {cookies} from 'next/headers';
export const site=()=> (process.env.NEXT_PUBLIC_SITE_URL || 'http://localhost:3000').replace(/\/$/,'');
export async function db(){const c=await cookies();return createServerClient(process.env.NEXT_PUBLIC_SUPABASE_URL!,process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,{cookies:{getAll(){return c.getAll()},setAll(items){try{items.forEach(({name,value,options})=>c.set(name,value,options))}catch{}}}})}

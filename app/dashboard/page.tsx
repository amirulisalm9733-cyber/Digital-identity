import {db} from '@/lib/db';import {redirect} from 'next/navigation';import Editor from './editor';
export const dynamic='force-dynamic';
export default async function Dashboard(){const s=await db();const {data:{user}}=await s.auth.getUser();if(!user)redirect('/login');const {data:p,error}=await s.from('applications').select('*').eq('id',user.id).maybeSingle();if(error)throw error;return <section><h1>Client Dashboard</h1><Editor initial={p} email={user.email||''}/></section>}

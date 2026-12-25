import {db} from '@/lib/db';import {redirect} from 'next/navigation';import Admin from './panel';
export const dynamic='force-dynamic';
export default async function Page(){const s=await db();const {data:{user}}=await s.auth.getUser();if(!user)redirect('/login');const {data:ok}=await s.rpc('is_admin');if(!ok)return <section>Admin access required.</section>;const {data,error}=await s.from('applications').select('*').order('updated_at',{ascending:false});if(error)throw error;return <section><h1>Admin Dashboard</h1><p>Total applications: {data?.length||0}</p><Admin items={data||[]}/></section>}

import {publicDb} from '@/lib/public';import {site} from '@/lib/db';import type {MetadataRoute} from 'next';
export const dynamic='force-dynamic';
export default async function sitemap():Promise<MetadataRoute.Sitemap>{const out:MetadataRoute.Sitemap=[{url:site()}];let start=0;while(true){const {data,error}=await publicDb().from('published_profiles').select('slug,updated_at').order('slug').range(start,start+999);if(error)throw error;for(const p of data||[])out.push({url:site()+'/person/'+p.slug,lastModified:p.updated_at});if(!data||data.length<1000)break;start+=1000}return out}

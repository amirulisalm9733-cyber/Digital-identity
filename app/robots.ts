import {site} from '@/lib/db';import type {MetadataRoute} from 'next';
export default function robots():MetadataRoute.Robots{return {rules:{userAgent:'*',allow:'/',disallow:['/admin','/dashboard','/login','/auth/']},sitemap:site()+'/sitemap.xml'}}

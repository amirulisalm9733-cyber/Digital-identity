import './style.css';
import Link from 'next/link';
import {site} from '@/lib/db';
export const metadata={metadataBase:new URL(site()),title:{default:'MY DIGITAL IDENTITY',template:'%s | MY DIGITAL IDENTITY'},description:'Professional digital identity profiles, reviewed and published with consent.'};
export default function Layout({children}:{children:React.ReactNode}){return <html lang="en"><body><header><nav><Link className="brand" href="/">◈ MY DIGITAL IDENTITY</Link><div><Link href="/login">Account</Link> <Link href="/dashboard">Dashboard</Link> <Link href="/admin">Admin</Link></div></nav></header><main>{children}</main><footer>© MY DIGITAL IDENTITY · Your Identity. Your Digital World.</footer></body></html>}

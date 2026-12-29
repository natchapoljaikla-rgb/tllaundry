# TL LAUNDRY — Meta photo import API

This Cloudflare Worker is the server-side bridge between the GitHub Pages website and Meta Graph API. It keeps the Page Access Token in Worker secrets; **never put tokens in HTML, JavaScript served by GitHub Pages, or Git commits**.

## Current state

- Worker source is prepared in `meta-worker/worker.js`.
- The public website is hosted on GitHub Pages and cannot safely store Meta secrets.
- No Meta App, Page ID, Page Access Token, or Cloudflare Worker deployment has been configured yet.
- The API reads albums and album photos only. It does not publish, edit, or delete Facebook content.

## Meta permissions

For a Page you administer, Meta's Page Photos reference currently documents a Page access token and `pages_read_engagement` plus `pages_show_list` for reading uploaded Page photos. The albums edge and individual album photos edge are documented separately. Meta may require additional feature access depending on Page/app status and the data requested.

Official references:
- https://developers.facebook.com/docs/graph-api/reference/page/
- https://developers.facebook.com/docs/graph-api/reference/page/photos/
- https://developers.facebook.com/docs/graph-api/reference/album/
- https://developers.facebook.com/docs/graph-api/reference/album/photos/

## Deploy the Worker

1. Create a Meta App under the Page owner's/organization's authorized Meta developer account.
2. Add the required Facebook Login / Graph API setup and grant only the permissions needed to read the Page.
3. Use Graph API Explorer to select the app, grant `pages_show_list` and `pages_read_engagement`, then request `me/accounts?fields=name,id,access_token,tasks`. Confirm the target Page and copy its Page ID and Page Access Token privately.
4. Create a Cloudflare Worker and deploy this file as its entry point.
5. Add Worker environment variables:
   - `META_PAGE_ID` — the Page ID
6. Add Worker secret:
   - `META_PAGE_ACCESS_TOKEN` — the Page Access Token
7. Restrict the Worker admin endpoints using Cloudflare Access (or another server-side authentication layer) before using them for internal curation. The CORS allow-list is not authentication.
8. Test `/health`, then `/api/albums`, then `/api/albums/{ALBUM_ID}/photos`.

## Security and publishing workflow

- Do not send tokens in chat or commit them to GitHub.
- Keep the import/admin interface protected; GitHub Pages is public and static.
- Import selected approved images into a managed image store before public display. Keep original Facebook links as source references.
- Add project title, industry, location (only if approved), date (if known), equipment and caption manually or from verified project records.
- Require human approval before each Project Reference becomes public.
- Implement pagination for albums and photos when the initial 100 results are not sufficient.
- Consider token expiration, revocation and Meta App Review requirements before production use.

## API routes

- `GET /health`
- `GET /api/albums`
- `GET /api/albums/{album_id}/photos`

Only read operations are implemented.

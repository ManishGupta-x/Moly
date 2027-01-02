# Moly web demo

Open [index.html](public/index.html) in a browser. The site runs from static files. Everything in the phone uses sample data and resets on reload. That includes any avatar or skin you unlock, rewards and simulated Heart packs.

The source for GitHub Pages is the root of the `gh-pages` branch. Its contents come from this branch’s `site/public` directory. The `.nojekyll` file lets Pages serve the files directly.

## Legal pages

- Replace the placeholder copy in [privacy.html](public/privacy.html) when the privacy policy is approved.
- Replace the placeholder copy in [terms.html](public/terms.html) when the Terms & Conditions are approved.

Keep those filenames so the links stay stable. The placeholder pages use `noindex`. Remove it on each page if the approved document should appear in search results.

## GitLab Pages

The root [CI configuration](../.gitlab-ci.yml) publishes `site/public/` from the GitLab project’s default branch. The project can contain just the site files and CI configuration. There is no dependency install or build step.

Use the GitLab project’s **Deploy → Pages** page to find its URL after the pipeline succeeds. The demo uses relative asset paths, so the phone and legal pages work at the project URL or a custom domain. [GitLab Pages guide](https://docs.gitlab.com/user/project/pages/)

## GitHub Pages

Commit the source changes, then export the public directory with `git subtree split --prefix=site/public HEAD`. Push the resulting commit to `refs/heads/gh-pages` with a regular, fast-forward push. If Git rejects the push, inspect the remote branch before updating it. Check the live site and both legal links after deployment.

For the first deployment, a repository maintainer needs to select **Settings → Pages → Deploy from a branch → gh-pages → /(root)** and save. GitHub shows the site URL after deployment. [GitHub Pages setup](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site)

# Phase 0: my project's delivery path

Fill this in at work, a few cells a day. Keep it inside TCS: no client names, hostnames or screenshots in any public copy.

## The path a change takes

| Stage | Tool we use | Who owns it | What I know / don't know (?) | Phase that teaches it |
| --- | --- | --- | --- | --- |
| Code | | | | 3 |
| Build | | | | 3, 4 |
| Test | | | | 3 |
| Deploy | | | | 3, 5, 6 |
| Run | | | | 5, 6 |
| Monitor | | | | 7 |

My part (the boxes my tickets touch):

## Questions for colleagues (tick as answered)

- [ ] Where does the code live, and which branch gets deployed?
- [ ] What starts a build? Which tool runs it?
- [ ] Where does the built artifact go?
- [ ] Where does the app run: VMs, Kubernetes, a cloud service, on-prem? What does "hybrid" mean here?
- [ ] How do we roll back a bad deploy?
- [ ] Where do logs go? Who gets alerted, and how?
- [ ] Where do passwords and keys live?

## Level 2: one change, end to end

| Step | Value |
| --- | --- |
| Ticket | |
| Commit SHA | |
| Pipeline / build number | |
| Artifact name and version | |
| Environments it passed through (with dates) | |
| Date it reached production | |
| Where its logs were on release day | |

Rollback steps, as a new joiner would follow them:

1.
2.
3.

## Level 3: one manual step worth automating

| | |
| --- | --- |
| The step | |
| How often it happens | |
| Time per run | |
| How it fails | |
| How I'd automate it | |

## The 2 a.m. drill

Who is alerted, through what, what they check first, how they decide to roll back:

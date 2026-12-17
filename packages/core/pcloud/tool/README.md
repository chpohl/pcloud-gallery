# Tests against a real pCloud account

The programs here test what pCloud's interface really does on a real account. A maintainer runs them by hand. They take a token from the environment and print neither the token nor any file or folder name.

## A registration with pCloud

cumuvue ships no client id: whoever logs in needs their own registration with pCloud (see [the design decision](../../../../docs/design/design-decisions.md#dd260-every-user-registers-their-own-app-with-pcloud)). In [pCloud's app console](https://docs.pcloud.com/my_apps/) the registration needs:

- access to all folders, with write access; this cannot be changed after the app is created;
- "Allow implicit grant" switched on, which is the login without a secret;
- the return addresses (redirect URIs) `io.github.chpohl.cumuvue:/login` for the app, `io.github.chpohl.cumuvue.test:/login` for the test build, and `http://localhost/cumuvue` for the login from a browser below.

pCloud approves a new registration before it can be used, which took a day or two. The console then shows its client id. Keep it and the token out of the repository.

## A token by hand

1. In a browser on a computer, open this address with your client id in place of `CLIENT_ID`:

   ```
   https://my.pcloud.com/oauth2/authorize?response_type=token&client_id=CLIENT_ID&redirect_uri=http%3A%2F%2Flocalhost%2Fcumuvue
   ```

2. Log in and allow the access. The browser is sent to `http://localhost/cumuvue#access_token=...&hostname=...` and reports that it cannot open the page; nothing listens there, and what follows the `#` never leaves the browser.
3. Click into the address bar to see the whole address, and take from it `access_token` (the token) and `hostname` (`api.pcloud.com` or `eapi.pcloud.com`, the account's region).

pCloud's tokens [do not expire](https://docs.pcloud.com/methods/oauth_2.0/index.html). To end one, remove the app's access in the account's settings on pCloud's website.

## list_folder.dart

Shows whether the login reaches folders anywhere in the account. Give it the number of a folder the app did not create, for example a folder of photos: open the folder on pCloud's website and take the number after `folder=` in the address.

From the checkout's top folder, with only Docker installed:

```sh
read -rs PCLOUD_TOKEN && export PCLOUD_TOKEN   # paste the token; it is not shown and not kept in the shell's history
export PCLOUD_HOSTNAME=eapi.pcloud.com
tool/in-container sh -c 'cd packages/core/pcloud && dart run tool/list_folder.dart FOLDER_NUMBER'
unset PCLOUD_TOKEN PCLOUD_HOSTNAME
```

It prints how many folders and files lie directly in the account's top folder, and how many lie anywhere below the given folder. By [pCloud's documentation](https://docs.pcloud.com/methods/folder/listfolder.html) folders that others share with the account are listed too. When pCloud refuses a listing it prints pCloud's error number instead (0 for an answer it cannot read); when pCloud cannot be reached it prints only the kind of failure.

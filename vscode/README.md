# My VS Code setup

VS Code is my daily editor for development and AI-assisted work. This page lists the extensions I install across my machines and the settings I use with them.

## Extensions

| Extension | What I use it for |
| --- | --- |
| [Markdown Editor for Humans](https://marketplace.visualstudio.com/items?itemName=concretio.markdown-for-humans) | Reading and editing project notes, plans, and documentation in a visual editor while keeping the files as plain Markdown in Git. |

### Markdown Editor for Humans

The extension ID is `concretio.markdown-for-humans`. Open a Markdown file, then choose **Reopen Editor With… → Visual Editor (Markdown Editor for Humans)**. To use it for Markdown by default, select **Configure default editor for '*.md'…** from the editor picker.

#### Frontmatter preview

[PR #198](https://github.com/concretios/markdown-for-humans/pull/198) adds two YAML frontmatter styles. **Properties** shows YAML as readable fields, with an **Edit YAML** button. **Guided YAML** keeps the source visible and adds colors, indentation guides, and shading for multiline values. The preview carries the base version `0.4.7` and requires VS Code 1.98.0 or newer.

1. Copy the same `markdown-for-humans-0.4.7-pr198-d12c998.vsix` file to each computer. The filename identifies the preview because VS Code displays the base version.
2. In the VS Code profile where you want it, open the Command Palette, run **Extensions: Install from VSIX…**, and select the file. Reload if VS Code prompts you. You can also install it from a terminal:

   ```sh
   code --install-extension "./markdown-for-humans-0.4.7-pr198-d12c998.vsix" --force
   ```

   The `--force` flag lets the preview replace an existing installation with the same version. For a named VS Code profile, append `--profile "Profile Name"`. [VS Code's VSIX installation guide](https://code.visualstudio.com/docs/configure/extensions/extension-marketplace#_install-from-a-vsix) covers both methods.

3. To start in the Properties view, add this to your VS Code user settings. Use `"guided"` for Guided YAML.

   ```json
   {
     "markdownForHumans.frontmatter.style": "properties"
   }
   ```

The preview is a local build from [commit `d12c998`](https://github.com/TheLinuxGuy/markdown-for-humans/commit/d12c9988ee8bf79dbd451495c1d33d169bf88fd2). To reproduce it, check out that commit from the fork and run `npm ci` followed by `npm run package:release`.

#### Return to the Marketplace build

Once a Marketplace release includes the frontmatter feature, uninstall the preview from each profile, then reinstall **Markdown Editor for Humans** from the [VS Code Marketplace](https://marketplace.visualstudio.com/items?itemName=concretio.markdown-for-humans). VS Code disables auto-update by default for VSIX installs. Check the extension's **Auto Update** option after switching back.

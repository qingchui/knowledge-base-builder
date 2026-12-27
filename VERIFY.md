# 防伪验证指南（VERIFY）

**作者**：青棰（GitHub: [qingchui](https://github.com/qingchui)）
**官方来源（唯一）**：<https://github.com/qingchui/knowledge-base-builder>
**当前版本**：v1.0.0（签名 tag，基线 2026-12-28）

本作品带三层防伪：① 文内署名与官方来源声明；② 全文件 SHA-256 哈希清单 + 作者 SSH 私钥签名；③ 公开仓库的签名 tag（GitHub 显示 Verified）。**任何来路不明的副本，用下面任一方法对照官方来源验证。**

## 方法一：看 GitHub Verified 徽章（最快）

打开官方仓库 → tags / commits 页面，`v1.0.0` 及提交带 **Verified** 徽章 = GitHub 已用作者登记的公钥验证过签名。没有徽章或仓库地址不对 = 可疑。

## 方法二：哈希校验（防篡改，任何平台）

在副本根目录执行（PowerShell）：

```powershell
# -Encoding UTF8 必须带：Windows PowerShell 5.1 默认按 GBK 读，中文路径会乱码导致校验失败
Get-Content SHA256SUMS.txt -Encoding UTF8 | ForEach-Object {
    $hash, $path = $_ -split '  ', 2
    $actual = (Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash.ToLower()
    if ($actual -ne $hash) { "FAIL $path" } else { "OK   $path" }
}
```

全部 OK = 内容与清单一致。但注意：**清单本身也可能被伪造**，所以还要方法三验证清单上的签名。

## 方法三：验证作者 SSH 签名（防冒充，不依赖 GitHub）

前提：副本里有 `SHA256SUMS.txt.sig`、`allowed_signers`（内含作者公钥）。执行：

```powershell
# PowerShell：借 cmd 做字节级重定向。
# 注意：PowerShell 不支持 < 重定向，而管道会给内容追加一个换行字节，导致验签失败——必须用下面这行。
cmd /c "ssh-keygen -Y verify -f allowed_signers -I qingchui -n file -s SHA256SUMS.txt.sig < SHA256SUMS.txt"
```

```bash
# bash / Git Bash
ssh-keygen -Y verify -f allowed_signers -I qingchui -n file -s SHA256SUMS.txt.sig < SHA256SUMS.txt
```

输出 `Good "file" signature for qingchui ...` = 清单确实由作者私钥签署、未被改动。**没有作者私钥的人伪造不出这个签名。**

> 公钥也可从官方仓库 `signing-key.pub` 或 GitHub 账号 qingchui 的 Signing Keys 页面核对，防止副本里夹带假公钥。
> 作者公钥指纹（SHA256）：`LL3vbxRLM3xCwy/TLAldQAKcbWb5QtTT87POKS1fI98`，可用 `ssh-keygen -lf signing-key.pub` 复核。

## 方法四：验证签名 tag（git 用户）

```bash
git clone https://github.com/qingchui/knowledge-base-builder.git
cd knowledge-base-builder
git config gpg.ssh.allowedSignersFile allowed_signers
git tag -v v1.0.0
```

输出 `Good "git" signature for qingchui ...` = 该版本确由作者签署。

## 验证通过意味着什么

- **内容源自作者 qingchui（青棰），且自签署后未被改动**；
- 不改变许可证义务：转发须署名、禁商用、禁演绎（见 LICENSE）；
- 作者发布新版本时会打新的签名 tag 并更新清单；旧版本仍可验证，但以官方仓库最新版本为准。

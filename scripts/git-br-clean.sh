#!/bin/bash

current_dir=""

delete_branches() {
    # 使用存储的目录或提示输入
    read -p "请输入要操作的 Git 项目目录（留空使用上次目录）: " project_dir
    [ -n "$project_dir" ] && current_dir="$project_dir"
    
    # 检查目录有效性
    if [ ! -d "$current_dir" ]; then
        echo "目录未设置或不存在，请重新输入"
        current_dir=""
        return 1
    fi

    if ! git -C "$current_dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        echo "$current_dir 不是有效的 Git 仓库"
        current_dir=""
        return 1
    fi

    # 获取分支前缀
    read -p "请输入要删除的本地分支前缀(当前目录: ${current_dir}): " prefix
    branches=$(git -C "$current_dir" branch --list "$prefix*")

    if [ -z "$branches" ]; then
        echo "未找到以 '$prefix' 开头的分支"
        return 0
    fi

    echo "即将删除分支:"
    echo "$branches"
    read -p "确认删除？(y/n): " confirm

    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        while IFS= read -r branch; do
            branch=$(sed 's/^[ *]*//' <<< "$branch")
            if git -C "$current_dir" branch -D "$branch"; then
                echo "已删除: $branch"
            else
                echo "删除失败: $branch"
            fi
        done <<< "$branches"
    else
        echo "取消操作"
    fi
}

# 主循环
while true; do
    delete_branches
    read -p "是否继续操作？(y/n): " continue
    [[ "$continue" =~ ^[Nn]$ ]] && break
done

echo "脚本执行完毕"
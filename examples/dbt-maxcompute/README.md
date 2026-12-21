# dbt 与 MaxCompute 验证示例

使用合成的用户、订单和事件表，演示依赖分析、分层建模、指标计算与结果验收。默认在内存 DuckDB 中运行。所有样例值和评分规则均为测试设计，不能用于实际风控决策。

- [指标定义和四个验收样例](docs/metrics.md)
- [离线依赖图](dependency-viz.html) 下载后在浏览器中打开，点击上游名称可定位对应节点。
- [独立冒烟模型](models/staging/stg_test.sql) 仅返回一行常量，可单独检查连接。

## 本地验证

在本目录使用 Python 3.11 和 dbt Core。将示例配置复制到隔离目录，避免复用个人默认连接。已有本地配置时请保留原文件。

```sh
python3.11 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
cp -n profiles/profiles.yml.example profiles/profiles.yml
export DBT_SEND_ANONYMOUS_USAGE_STATS=false
dbt build --profiles-dir profiles --target offline
python scripts/lineage.py --check
dbt parse --profiles-dir profiles --target sandbox --no-partial-parse
```

离线构建共 24 项，包括 3 张种子表、6 个模型和 15 项数据测试。内存库随进程退出而释放。更新模型后，先构建，再运行 `python scripts/lineage.py` 从当前 manifest 生成依赖图。图中只输出该项目的模型、种子表名称及其引用关系。

## MaxCompute 验证范围

`sandbox` 的默认地址和参数仅供解析。解析成功说明适配器能识别项目和模型依赖，实际执行 SQL、建表权限及方言兼容性仍需在隔离环境验证。

如需验证连接，请使用专用测试项目，通过环境变量 `DEMO_PROJECT`、`DEMO_SCHEMA`、`DEMO_ENDPOINT` 和密钥变量 `DBT_ENV_SECRET_DEMO_ID`、`DBT_ENV_SECRET_DEMO_SECRET` 注入参数。确认目标后可执行以下命令，它会在测试项目中创建或替换冒烟视图。

```sh
dbt build --profiles-dir profiles --target sandbox --select stg_test
```

保留实际连接配置、日志与生成的 manifest 在本机。提交示例时只使用人工构造的种子数据。

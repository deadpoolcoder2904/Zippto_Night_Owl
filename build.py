import duckdb, os
db=duckdb.connect()
db.execute(open('sql/01_clean.sql').read())
os.makedirs('data',exist_ok=True)
def split(p): return [q.strip() for q in open(p).read().split(';') if q.strip()]
for q in split('sql/02_answers.sql'):
    n=q.split('\n')[0].split()[1].lower()
    db.execute(q).df().to_csv(f'data/{n}.csv',index=False)
for q in split('sql/03_insights.sql'):
    lines=q.split('\n')
    n=[l for l in lines if l.startswith('-- ') and 'Run after' not in l][0].split()[1]
    df=db.execute(q).df(); df.to_csv(f'data/{n}.csv',index=False)
    if n!='weekly_orders': print(n); print(df.to_string(index=False))

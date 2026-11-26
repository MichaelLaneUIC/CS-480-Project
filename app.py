<!doctype html>
<title>Coffee Shop DB</title>
<style>
 body{font-family:system-ui,sans-serif;max-width:900px;margin:2rem auto;padding:0 1rem}
 nav a{margin-right:1rem} table{border-collapse:collapse;width:100%;margin-top:1rem}
 th,td{border:1px solid #ccc;padding:.35rem .6rem;text-align:left} th{background:#f3f3f3}
 .ok{color:#116611}.err{color:#aa1111}
</style>
<nav><a href="/">Home</a><a href="/products">Products</a><a href="/customers">Customer search</a><a href="/report">Report</a><a href="/review/new">Add review</a></nav>
<hr>
{% block body %}{% endblock %}

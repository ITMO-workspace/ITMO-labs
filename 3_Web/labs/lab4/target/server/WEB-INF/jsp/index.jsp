<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="web.daos.PointDao" %>
<%@ page import="web.models.Point" %>

<%
    PointDao points = (PointDao) request.getSession().getAttribute("bean");
    String pointsJson = "[]";
    if (points != null) {
        pointsJson = new com.google.gson.Gson().toJson(points.getPoints());
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="css/common.css">
    <link rel="stylesheet" href="css/main.css">
    <link rel="stylesheet" href="css/header.css">
    <link rel="stylesheet" href="css/warning.css">
    <link rel="stylesheet" href="css/result_table.css">
    <link rel="stylesheet" href="css/form.css">
    <link rel="stylesheet" href="css/canvas.css">
    <title>Lab 3</title>
</head>
<body>
    <div class="warning">
        <h3 class="warning-title">Ошибка в вводе данных!</h2>
        <p class="warning-text"></p>
        <hr class="white-line">
        <button class="warning-close" href="" class="close">OK</a>
    </div>
    <header>
        <p>Веб-программирование, Лабораторная работа №3, Вариант 320996</p>
        <p>Бых Даниил Максимович, P3209</p>
    </header>
    <div class="wrapper">
        <canvas id="canvas"></canvas>

        <form method="GET" id="main-form" th:action="@{/check}">
            <div class="input-holder" id="x-input-holder">
                <p>Выберите X из списка:</p>
                <select name="x" id="X-input" required>
                    <option value="-4" selected>-4</option>
                    <option value="-3">-3</option>
                    <option value="-2">-2</option>
                    <option value="-1">-1</option>
                    <option value="0">0</option>
                    <option value="1">1</option>
                    <option value="2">2</option>
                    <option value="3">3</option>
                    <option value="4">4</option>
                </select>
            </div>

            <div class="input-holder" id="y-input-holder">
                <p>Введите Y (-3 ... 5)</p>
                <input type="text" name="y" id="Y-input" required>
            </div>

            <div class="input-holder" id="r-input-holder">
                <p>Введите R (1 ... 4)</p>
                <input type="text" name="r" id="R-input" required>
            </div>
            <input class="gray-rounded-btn" id="submit" type="submit" value="Отправить">
        </form>

        <table id="result-table">
            <tr>
                <td colspan="5" id="outputContainer">
                <% PointDao dao = (PointDao) request.getSession().getAttribute("bean");
                    if (dao == null) {
                %>
                <h4>
                    <span id="notifications" class="outputStub notification">Нет результатов</span>
                </h4>
                <table id="result-table">
                    <tr>
                    <th>X</th>
                    <th>Y</th>
                    <th>R</th>
                    <th>Результат</th>
                    </tr>
                </table>
                <% } else { %>
                <table id="result-table">
                    <tr>
                    <th>X</th>
                    <th>Y</th>
                    <th>R</th>
                    <th>Результат</th>
                    </tr>
                    <% for (Point point : dao.getPoints()) { %>
                    <tr>
                    <td>
                        <%= point.getX() %>
                    </td>
                    <td>
                        <%= point.getY() %>
                    </td>
                    <td>
                        <%= point.getR() %>
                    </td>
                    <td>
                        <%= point.isInArea() ? "<p> Попал </p>" : "<p>Промазал </p>" %>
                    </td>
                    </tr>
                    <% } %>
                </table>
                <% } %>
                </td>
            </tr>
        </table>
    </div>

</body>

<script id="session-points" type="application/json">
    <%= pointsJson %>
</script>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script type="module" src="js/form.js"></script>
<script type="module" src="js/warning.js"></script>
<script type="module" src="js/canvas.js"></script>
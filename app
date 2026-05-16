import sqlite3
from tkinter import *
from datetime import datetime
import os

db = sqlite3.connect("base1.db")
c = db.cursor()
try:
    c.execute("""CREATE TABLE IF NOT EXISTS task (
            day integer,
            month integer,
            task text,
            priority integer
    )""")
    db.commit()
except Exception as err:
    print(err)

root = Tk()
root.title("Планировщик времени")
root.geometry("1000x600")

frame = Frame(root, bg="#d1dbeb")
frame.place(relx=0, rely=0, relwidth=1, relheight=1)


def show_message(text, color="red"):
    msg = Label(frame, text=text, fg=color, bg="#d1dbeb", font=("Arial", 10, "bold"))
    msg.pack(anchor=S)
    frame.after(2000, msg.destroy)
    return None


def get_data(need_task=True, need_priority=True):
    try:
        day = int(entry_day.get())
        month = int(entry_month.get())
        task = entry_task.get().strip()

        priority_raw = entry_priority.get()
        priority = int(priority_raw) if priority_raw else None

        if not (1 <= day <= 31): return show_message("День: 1-31")
        if not (1 <= month <= 12): return show_message("Месяц: 1-12")

        if need_task and not task:
            return show_message("Опишите задачу")

        if need_priority:
            if priority is None or not (1 <= priority <= 3):
                return show_message("Приоритет: 1-3")

        return {
            'day': day,
            'month': month,
            'task': task,
            'priority': priority
        }
    except ValueError:
        return show_message("В полях даты и приоритета должны быть числа")


Label(frame, text="День (1-31):", bg="#d1dbeb").place(relx=0.4, rely=0.05)
entry_day = Entry(frame, width=10);
entry_day.place(relx=0.5, rely=0.05)

Label(frame, text="Месяц (1-12):", bg="#d1dbeb").place(relx=0.4, rely=0.1)
entry_month = Entry(frame, width=10);
entry_month.place(relx=0.5, rely=0.1)

Label(frame, text="Задача:", bg="#d1dbeb").place(relx=0.4, rely=0.15)
entry_task = Entry(frame, width=25);
entry_task.place(relx=0.5, rely=0.15)

Label(frame, text="Приоритет (1-3):", bg="#d1dbeb").place(relx=0.4, rely=0.2)
entry_priority = Entry(frame, width=10);
entry_priority.place(relx=0.5, rely=0.2)


def save():
    data = get_data()
    if not data: return

    try:
        c.execute("INSERT INTO task VALUES (?, ?, ?, ?)",
                  (data['day'], data['month'], data['task'], data['priority']))
        db.commit()
        show_message("✓ Сохранено", "green")
        for e in [entry_day, entry_month, entry_task, entry_priority]: e.delete(0, END)
    except:
        show_message("Ошибка сохранения")


def print_task():
    c.execute("SELECT * FROM task ORDER BY month, day")
    items = c.fetchall()
    if not items:
        show_message("Задач пока что нет", "blue")
        return

    if hasattr(frame, 'tasks_area'):
        frame.tasks_area.destroy()

    frame.tasks_area = Frame(frame, bg="#d1dbeb")
    frame.tasks_area.place(relx=0.3, rely=0.3)

    Label(frame.tasks_area, text="Все задачи:", bg="#d1dbeb", font=("Arial", 10, "bold")).pack(pady=10)
    for i, item in enumerate(items, 1):
        text = f"{i}. {item[0]}.{item[1]}: {item[2]} (приоритет: {item[3]})"
        Label(frame.tasks_area, text=text, bg="#d1dbeb", justify=LEFT).pack(padx=2, anchor="w")


def today_tasks():
    """Функция для отображения всех задач на введенную дату"""
    data = get_data(need_task=False, need_priority=False)
    if not data: return

    c.execute("SELECT * FROM task WHERE month = ? AND day = ? ORDER BY priority",
              (data['month'], data['day']))
    items = c.fetchall()

    if not items:
        show_message(f"На {data['day']}.{data['month']} задач нет", "blue")
        return

    if hasattr(frame, 'tasks_area'):
        frame.tasks_area.destroy()

    frame.tasks_area = Frame(frame, bg="#d1dbeb")
    frame.tasks_area.place(relx=0.3, rely=0.3)

    Label(frame.tasks_area,
          text=f"Все задачи на {data['day']}.{data['month']}:",
          bg="#d1dbeb", font=("Arial", 10, "bold")).pack(pady=10)

    for item in items:
        Label(frame.tasks_area,
              text=f"{item[2]} (приоритет: {item[3]})",
              bg="#d1dbeb").pack(anchor="w", pady=2)


def today_priority():
    data = get_data(need_task=False, need_priority=True)
    if not data: return

    c.execute("SELECT * FROM task WHERE month = ? AND day = ? AND priority = ?",
              (data['month'], data['day'], data['priority']))
    items = c.fetchall()

    if not items:
        show_message(f"На {data['day']}.{data['month']} задач с приоритетом {data['priority']} нет", "blue")
        return

    if hasattr(frame, 'tasks_area'):
        frame.tasks_area.destroy()

    frame.tasks_area = Frame(frame, bg="#d1dbeb")
    frame.tasks_area.place(relx=0.3, rely=0.3)

    Label(frame.tasks_area,
          text=f"Задачи на {data['day']}.{data['month']} с приоритетом {data['priority']}:",
          bg="#d1dbeb", font=("Arial", 10, "bold")).pack(pady=10)

    for item in items:
        Label(frame.tasks_area, text=f"{item[2]}", bg="#d1dbeb").pack(anchor="w", padx=2)


def b_del():
    c.execute("DELETE FROM task")
    db.commit()
    show_message("База очищена", "black")


def week():
    data = get_data(need_task=False, need_priority=False)
    if not data: return

    c.execute("SELECT * FROM task WHERE month = ? AND day BETWEEN ? AND ?",
              (data['month'], data['day'], data['day'] + 7))
    items = c.fetchall()

    if not items:
        show_message("На неделю задач нет", "blue")
        return

    if hasattr(frame, 'tasks_area'):
        frame.tasks_area.destroy()

    frame.tasks_area = Frame(frame, bg="#d1dbeb")
    frame.tasks_area.place(relx=0.3, rely=0.3)

    Label(frame.tasks_area, text=f"Задачи на неделю с {data['day']}.{data['month']}:", bg="#d1dbeb",
          font=("Arial", 10, "bold")).pack(pady=10)
    for item in items:
        Label(frame.tasks_area, text=f"{item[0]}.{item[1]}: {item[2]}", bg="#d1dbeb").pack(anchor="w", padx=2)


def week_priority():
    data = get_data(need_task=False, need_priority=True)
    if not data: return

    c.execute("SELECT * FROM task WHERE month = ? AND day BETWEEN ? AND ? AND priority = ?",
              (data['month'], data['day'], data['day'] + 7, data['priority']))
    items = c.fetchall()

    if not items:
        show_message("Ничего не найдено", "blue")
        return

    if hasattr(frame, 'tasks_area'):
        frame.tasks_area.destroy()

    frame.tasks_area = Frame(frame, bg="#d1dbeb")
    frame.tasks_area.place(relx=0.3, rely=0.3)

    Label(frame.tasks_area, text=f"Приоритет {data['priority']} (неделя):", bg="#d1dbeb",
          font=("Arial", 10, "bold")).pack(pady=10)
    for item in items:
        Label(frame.tasks_area, text=f"{item[0]}.{item[1]}: {item[2]}", bg="#d1dbeb").pack(anchor="w", padx=2)


def export_to_ics():
    try:
        c.execute("SELECT * FROM task ORDER BY month, day")
        tasks = c.fetchall()

        if not tasks:
            show_message("Нет задач для экспорта", "orange")
            return

        ics = "BEGIN:VCALENDAR\nVERSION:2.0\n"

        year = datetime.now().year

        for i, task in enumerate(tasks):
            day = str(task[0]).zfill(2)  # день
            month = str(task[1]).zfill(2)  # месяц

            ics += f"""BEGIN:VEVENT
UID:{year}{month}{day}-{i}@planner
DTSTART;VALUE=DATE:{year}{month}{day}
SUMMARY:{task[2]}
END:VEVENT
"""
        ics += "END:VCALENDAR"

        with open("tasks.ics", "w", encoding="utf-8") as f:
            f.write(ics)

        show_message("Файл tasks.ics создан, отправьте его на телефон", "green")

    except Exception as e:
        show_message(f"Ошибка: {e}")


Button(frame, text="Сохранить", fg="white", bg="#49c98d", command=save).place(relx=0.02, rely=0.25)
Button(frame, text="Все задачи", command=print_task).place(relx=0.11, rely=0.25)
Button(frame, text="Задачи на сегодня", command=today_tasks).place(relx=0.2, rely=0.25)
Button(frame, text="По приоритету на сегодня", command=today_priority).place(relx=0.34, rely=0.25)
Button(frame, text="Задачи на неделю", command=week).place(relx=0.52, rely=0.25)
Button(frame, text="По приоритету на неделю", command=week_priority).place(relx=0.65, rely=0.25)
Button(frame, text="Очистить всё", fg="white", bg="#c95a49", command=b_del).place(relx=0.82, rely=0.25)
Button(frame, text="Экспорт", fg="white", bg="#495ac9", command=export_to_ics).place(relx=0.92, rely=0.25)

root.mainloop()
db.close()

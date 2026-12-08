--  Индивидуальная работа: 20 программ на 20 языках программирования.
--  Раздел 1.1 — Ada. Параллельный расчёт остатков по независимым бюджетам.
--
--  Каждый бюджет содержит начальную сумму и список финансовых операций
--  (положительные и отрицательные целые числа). Для каждого бюджета
--  создаётся отдельная задача Ada (task). Задача складывает начальную сумму
--  со всеми операциями и возвращает итоговый остаток через точку входа
--  Report. Главная программа запускает все задачи, затем собирает
--  результаты и печатает остатки по каждому бюджету.
--
--  Формат ввода:
--    N                       — число бюджетов (1 .. Max_Budgets)
--    для каждого бюджета:
--      <сумма> <M>           — начальная сумма и число операций M
--      <op1> ... <opM>       — сами операции
--
--  Сборка:  gnatmake main.adb
--  Запуск:  main            (или main.exe в Windows)

with Ada.Text_IO;         use Ada.Text_IO;
with Ada.Integer_Text_IO; use Ada.Integer_Text_IO;
with Ada.Command_Line;    use Ada.Command_Line;

procedure Main is
   Max_Budgets    : constant Integer := 5;
   Max_Operations : constant Integer := 20;

   subtype Budget_Index is Integer range 1 .. Max_Budgets;

   type Operation_Array is array (1 .. Max_Operations) of Integer;

   type Budget is record
      Initial  : Integer;
      Ops      : Operation_Array;
      Op_Count : Natural;
   end record;

   type Budget_Array is array (Budget_Index) of Budget;

   Budgets : Budget_Array;

   --  Задача обработки одного бюджета. Start передаёт номер бюджета,
   --  Report возвращает вычисленный остаток (встреча с вызывающей стороной
   --  одновременно служит точкой синхронизации).
   task type Budget_Task is
      entry Start (Index : Budget_Index);
      entry Report (Value : out Integer);
   end Budget_Task;

   task body Budget_Task is
      Current : Budget_Index := 1;
      Total   : Integer := 0;
   begin
      accept Start (Index : Budget_Index) do
         Current := Index;
      end Start;

      Total := Budgets (Current).Initial;
      for I in 1 .. Budgets (Current).Op_Count loop
         Total := Total + Budgets (Current).Ops (I);
      end loop;

      accept Report (Value : out Integer) do
         Value := Total;
      end Report;
   end Budget_Task;

   N      : Integer;
   M      : Integer;
   Result : Integer;

begin
   Put_Line ("Параллельный расчёт остатков по бюджетам (Ada)");
   Put ("Число бюджетов (1..");
   Put (Max_Budgets, 0);
   Put ("): ");
   Get (N);

   if N < 1 or else N > Max_Budgets then
      Put_Line ("Ошибка: число бюджетов должно быть от 1 до" & Integer'Image (Max_Budgets));
      Set_Exit_Status (Failure);
      return;
   end if;

   for I in 1 .. N loop
      Put ("Бюджет ");
      Put (I, 0);
      Put (": начальная сумма и число операций: ");
      Get (Budgets (I).Initial);
      Get (M);

      if M < 0 or else M > Max_Operations then
         Put_Line ("Ошибка: число операций должно быть от 0 до" & Integer'Image (Max_Operations));
         Set_Exit_Status (Failure);
         return;
      end if;

      Budgets (I).Op_Count := M;
      if M > 0 then
         Put ("  Операции: ");
         for J in 1 .. M loop
            Get (Budgets (I).Ops (J));
         end loop;
      end if;
   end loop;

   declare
      --  Задачи создаются только для реально введённых бюджетов.
      Workers : array (Budget_Index range 1 .. Budget_Index (N)) of Budget_Task;
   begin
      --  Запускаем вычисления: все задачи работают параллельно.
      for I in Workers'Range loop
         Workers (I).Start (I);
      end loop;

      --  Дожидаемся результатов в порядке бюджетов.
      Put_Line ("Итоговые остатки:");
      for I in Workers'Range loop
         Workers (I).Report (Result);
         Put ("  Бюджет ");
         Put (I, 0);
         Put (": ");
         Put (Result, 0);
         New_Line;
      end loop;
   end;

exception
   when Ada.Text_IO.Data_Error =>
      Put_Line ("Ошибка: ожидалось целое число");
      Set_Exit_Status (Failure);
   when Ada.Text_IO.End_Error =>
      Put_Line ("Ошибка: входные данные закончились");
      Set_Exit_Status (Failure);
end Main;

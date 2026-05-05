import { useState, useEffect } from 'react';
import type { Todo } from '../types/todo';
import { loadTodos, saveTodos } from '../utils/storage';

/**
 * 할일 관리 커스텀 훅
 * @returns 할일 배열과 CRUD 함수들
 */
export function useTodos() {
  const [todos, setTodos] = useState<Todo[]>([]);

  // 초기 로드
  useEffect(() => {
    const loaded = loadTodos();
    setTodos(loaded);
  }, []);

  // todos 변경 시 자동 저장
  useEffect(() => {
    if (todos.length > 0 || localStorage.getItem('harness-todos')) {
      saveTodos(todos);
    }
  }, [todos]);

  /**
   * 새 할일 추가
   * @param text 할일 내용
   */
  const addTodo = (text: string) => {
    if (!text.trim()) {
      return;
    }

    const newTodo: Todo = {
      id: crypto.randomUUID(),
      text: text.trim(),
      completed: false,
      createdAt: new Date().toISOString(),
    };

    setTodos((prev) => [newTodo, ...prev]);
  };

  /**
   * 할일 완료 상태 토글
   * @param id 할일 ID
   */
  const toggleTodo = (id: string) => {
    setTodos((prev) =>
      prev.map((todo) =>
        todo.id === id ? { ...todo, completed: !todo.completed } : todo
      )
    );
  };

  /**
   * 할일 삭제
   * @param id 할일 ID
   */
  const deleteTodo = (id: string) => {
    setTodos((prev) => prev.filter((todo) => todo.id !== id));
  };

  /**
   * 완료된 할일 모두 삭제
   */
  const clearCompleted = () => {
    setTodos((prev) => prev.filter((todo) => !todo.completed));
  };

  return {
    todos,
    addTodo,
    toggleTodo,
    deleteTodo,
    clearCompleted,
  };
}

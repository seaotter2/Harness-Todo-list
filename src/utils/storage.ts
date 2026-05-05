import type { Todo } from '../types/todo';

const STORAGE_KEY = 'harness-todos';

/**
 * LocalStorage에서 할일 목록을 불러옵니다
 * @returns 저장된 할일 배열, 없으면 빈 배열
 */
export function loadTodos(): Todo[] {
  try {
    const stored = localStorage.getItem(STORAGE_KEY);
    if (!stored) {
      return [];
    }
    const parsed = JSON.parse(stored);
    return Array.isArray(parsed) ? parsed : [];
  } catch (error) {
    console.error('Failed to load todos from localStorage:', error);
    return [];
  }
}

/**
 * 할일 목록을 LocalStorage에 저장합니다
 * @param todos 저장할 할일 배열
 */
export function saveTodos(todos: Todo[]): void {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(todos));
  } catch (error) {
    console.error('Failed to save todos to localStorage:', error);
  }
}

/**
 * LocalStorage의 할일 목록을 모두 삭제합니다
 */
export function clearTodos(): void {
  try {
    localStorage.removeItem(STORAGE_KEY);
  } catch (error) {
    console.error('Failed to clear todos from localStorage:', error);
  }
}

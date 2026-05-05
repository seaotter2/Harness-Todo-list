import { useState } from 'react';
import { useTodos } from '../hooks/useTodos';
import { TodoInput } from './TodoInput';
import { TodoList } from './TodoList';
import type { TodoFilter } from '../types/todo';

/**
 * 할일 관리 메인 앱 컴포넌트
 */
export function TodoApp() {
  const { todos, addTodo, toggleTodo, deleteTodo, clearCompleted } = useTodos();
  const [filter, setFilter] = useState<TodoFilter>('all');

  // 필터링된 할일 목록
  const filteredTodos = todos.filter((todo) => {
    if (filter === 'active') return !todo.completed;
    if (filter === 'completed') return todo.completed;
    return true;
  });

  // 통계
  const activeCount = todos.filter((t) => !t.completed).length;
  const completedCount = todos.filter((t) => t.completed).length;

  return (
    <div className="min-h-screen py-8 px-4">
      <div className="max-w-2xl mx-auto">
        {/* 헤더 */}
        <header className="text-center mb-8">
          <h1 className="text-4xl font-semibold text-macos-text-primary mb-2">
            할일 관리
          </h1>
          <p className="text-macos-text-secondary">
            macOS 스타일의 간단하고 아름다운 할일 관리 앱
          </p>
        </header>

        {/* 메인 카드 */}
        <div className="bg-white rounded-macos-lg shadow-macos-lg p-6 mb-6 backdrop-blur-sm">
          <TodoInput onAdd={addTodo} />

          {/* 필터 탭 */}
          {todos.length > 0 && (
            <div className="flex gap-2 mb-6 p-1 bg-macos-gray-100 rounded-macos">
              {(['all', 'active', 'completed'] as TodoFilter[]).map((f) => (
                <button
                  key={f}
                  onClick={() => setFilter(f)}
                  className={`flex-1 px-4 py-2 rounded-lg text-sm font-medium transition-all duration-200
                    ${
                      filter === f
                        ? 'bg-white text-macos-text-primary shadow-macos-sm'
                        : 'text-macos-text-secondary hover:text-macos-text-primary'
                    }`}
                >
                  {f === 'all' && '전체'}
                  {f === 'active' && '진행중'}
                  {f === 'completed' && '완료'}
                </button>
              ))}
            </div>
          )}

          {/* 할일 목록 */}
          <TodoList
            todos={filteredTodos}
            onToggle={toggleTodo}
            onDelete={deleteTodo}
          />
        </div>

        {/* 하단 통계 */}
        {todos.length > 0 && (
          <div className="flex items-center justify-between px-4 text-sm text-macos-text-secondary">
            <span>
              {activeCount}개 남음 · {completedCount}개 완료
            </span>
            {completedCount > 0 && (
              <button
                onClick={clearCompleted}
                className="text-red-500 hover:text-red-600 transition-colors duration-200"
              >
                완료된 항목 삭제
              </button>
            )}
          </div>
        )}

        {/* 푸터 */}
        <footer className="text-center mt-12 text-sm text-macos-text-secondary">
          <p>하네스 엔지니어링 시스템 데모 프로젝트</p>
          <p className="mt-1">Vite + React + TypeScript + Tailwind CSS</p>
        </footer>
      </div>
    </div>
  );
}

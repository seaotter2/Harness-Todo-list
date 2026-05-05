/**
 * 할일 아이템 타입 정의
 */
export interface Todo {
  /** 고유 식별자 */
  id: string;
  /** 할일 내용 */
  text: string;
  /** 완료 여부 */
  completed: boolean;
  /** 생성 날짜 (ISO 8601 문자열) */
  createdAt: string;
}

/**
 * 할일 필터 타입
 */
export type TodoFilter = 'all' | 'active' | 'completed';

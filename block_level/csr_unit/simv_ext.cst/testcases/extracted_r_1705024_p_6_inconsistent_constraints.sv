class c_1705024_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705024_6;
    c_1705024_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11x1xx010x011xx0zxz1xz00xz1zxzxzzzzxzxzxxzxxxxzxxzzxzxzzxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

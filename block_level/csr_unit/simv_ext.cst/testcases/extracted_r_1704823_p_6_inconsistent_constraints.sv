class c_1704823_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704823_6;
    c_1704823_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzzz10x1zxxzx0xz0x000xxxz10z00zzxzzzxxzzzzzxxzzzxzxzxxzzxzxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

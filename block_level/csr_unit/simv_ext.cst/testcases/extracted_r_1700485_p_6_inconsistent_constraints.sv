class c_1700485_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700485_6;
    c_1700485_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz011zz0xzx1zxz0000xxxz10z001zzzzzxzxxzzzxzzxzxxxxxxxxzzxxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

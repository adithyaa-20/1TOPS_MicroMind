class c_1700621_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700621_6;
    c_1700621_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x000xxxz11100z0zzz100x101x0xz0x0xxxxzxxxzxxxxzxzxzxxzzzzzxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

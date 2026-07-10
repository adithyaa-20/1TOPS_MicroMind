class c_1704007_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704007_6;
    c_1704007_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xx00zzzxzx10zzz1xz0z1xzx10xxx0xxxxzxxzxxxxxzxzxzzxxxzxxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

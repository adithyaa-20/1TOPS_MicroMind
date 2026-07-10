class c_1703192_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703192_6;
    c_1703192_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxxxx001zx1xz0x0xx00x0011zx1zz0xzzxzxxzzzxzzxxxxzxxzxxxzxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

class c_1704925_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704925_6;
    c_1704925_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz011xxxz1x011z0zx0x1011xxxzz10xzzxzzxxxzxzxxzxzxzxzzxxxxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

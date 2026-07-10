class c_1702992_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702992_6;
    c_1702992_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz10x10zz1zz11xz0z000111101xx10zzzzzxxxxxzxxzxxxzzxxzzxxxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

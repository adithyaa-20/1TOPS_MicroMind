class c_1704998_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704998_6;
    c_1704998_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0010xz1x10zzzz111z00x110zx10x1zxzxxzxxzzzxxzzzzxzzxxxzzxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

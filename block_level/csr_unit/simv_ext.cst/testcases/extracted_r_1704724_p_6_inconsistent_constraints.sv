class c_1704724_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704724_6;
    c_1704724_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0z1x11zzzzzxxzzxx1x0z00xz0x001xxzzxzzxzzxzzzzzzxxxxzxxzzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

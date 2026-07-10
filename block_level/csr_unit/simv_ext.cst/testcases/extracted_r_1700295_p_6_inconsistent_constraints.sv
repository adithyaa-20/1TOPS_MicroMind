class c_1700295_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700295_6;
    c_1700295_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101z0z00xz00zx00zx10x101xz0z1z1xxxxxzzzzzxxzxxzzzxzxxxxzzxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

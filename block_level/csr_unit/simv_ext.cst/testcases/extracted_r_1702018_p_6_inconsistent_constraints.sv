class c_1702018_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702018_6;
    c_1702018_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001xzzz10x01zx1z0011x1x1zx00x0x0zxxzzzzxxxzxxxxxxzxxxxzxxxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

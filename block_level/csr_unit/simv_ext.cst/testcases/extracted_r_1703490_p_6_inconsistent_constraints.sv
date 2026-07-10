class c_1703490_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703490_6;
    c_1703490_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0x1x0zx10x10x101011z1000z110x0zzzzzzzxzzxxxxxxxxzxxxxzxxxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

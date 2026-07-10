class c_1701110_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701110_6;
    c_1701110_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x11zx10z10z110zx0x001000x1z0zxxxxxzxzzzzzzzzxxzxxxzxxzxxxzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

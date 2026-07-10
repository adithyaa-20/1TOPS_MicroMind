class c_1704000_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704000_6;
    c_1704000_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1xz11z0z0x11x01x10x1xxzx0110z0zzzzzzzxxxzzzzzzzxzzzzxzzxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

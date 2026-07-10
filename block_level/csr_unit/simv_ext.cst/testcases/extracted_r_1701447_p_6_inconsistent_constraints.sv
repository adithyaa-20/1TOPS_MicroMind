class c_1701447_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701447_6;
    c_1701447_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1x0z01x0zx10000x1z1z0x10x1z101zxzxzzzzxzzzzxzxzxzxxzzzxxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

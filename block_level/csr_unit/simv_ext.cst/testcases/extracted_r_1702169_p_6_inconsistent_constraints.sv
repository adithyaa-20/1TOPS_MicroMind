class c_1702169_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702169_6;
    c_1702169_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xxz1z0zxzz1x00xxx0x110x0z0xzx0zxzzxzzzzxxxzxxxxzzzzzzxxxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

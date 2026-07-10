class c_1704921_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704921_6;
    c_1704921_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx101xx1x0x1zxx1zx01x11zxz00zx1xxzxzxzxzzzzzxxxzzzzxxxzzzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

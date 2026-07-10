class c_1703734_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703734_6;
    c_1703734_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz00x11xzx0x1x0110zx1100xzzz00zxxxxzxzzxxxzxzzxzzxxzxxxzzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

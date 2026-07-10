class c_1703587_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703587_6;
    c_1703587_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x01010z1z011zx101z10x00zxx100xzzzxxzxzzxzzxzzxxxxzzxxzxxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

class c_1704635_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704635_6;
    c_1704635_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z1100zxx01z0xx11zz0x0x11z11z10xxxzzzzxxxzxzxzxxxzxzzxxxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

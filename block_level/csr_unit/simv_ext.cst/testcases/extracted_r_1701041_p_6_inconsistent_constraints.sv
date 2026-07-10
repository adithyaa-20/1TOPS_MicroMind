class c_1701041_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701041_6;
    c_1701041_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz01z00zz001110x01zz1zx11x0x00x1zzxzzxxzxzxzzxxxxzzxxxzxxxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

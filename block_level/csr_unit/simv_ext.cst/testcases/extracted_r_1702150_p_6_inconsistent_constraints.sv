class c_1702150_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702150_6;
    c_1702150_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xxxz10z1zx1zxxx1xxz1x01z1z001xzzzxzxzzxzxxxzxxxzzzxzzxxzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

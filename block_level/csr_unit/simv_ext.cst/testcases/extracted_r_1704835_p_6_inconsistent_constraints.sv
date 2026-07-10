class c_1704835_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704835_6;
    c_1704835_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z1xx0x10z00x0z11x0z1011xxx001xxxzxzxzzzzzxxzzzxzxzzxzxxxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

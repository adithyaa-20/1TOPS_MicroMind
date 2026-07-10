class c_1704749_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704749_6;
    c_1704749_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1xxxx00xzx0x111z1x0zz01zz0z011xxxzxxzxxxzzzxxxzzxxxxzzzzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

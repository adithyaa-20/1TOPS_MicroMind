class c_1703485_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703485_6;
    c_1703485_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx0x0xz10zxz0x1z1x1000xx111x10xxzxxzxxzzzzxzxzzzxzxxxxxxxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

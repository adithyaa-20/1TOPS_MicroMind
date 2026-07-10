class c_1700960_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700960_6;
    c_1700960_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz0z011z01zz000x0x0xzz1x1x101xzxzzzzxxzxxzzxxxxxxzxzzzzxzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

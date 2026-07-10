class c_1701800_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701800_6;
    c_1701800_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000x11000xx0xz1x0x0xzzzzzx1z1x0zxzzzxzxxxxxzzzzxzxzxzzxxzzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

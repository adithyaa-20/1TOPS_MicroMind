class c_1703681_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703681_6;
    c_1703681_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz001x0x10111z0z0100z0z0zzzxx01xzxxzzzzxzzzxzxzxzzzzxzzzxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

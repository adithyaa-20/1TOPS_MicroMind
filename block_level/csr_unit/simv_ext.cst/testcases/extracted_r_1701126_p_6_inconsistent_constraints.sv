class c_1701126_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701126_6;
    c_1701126_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0x10011x00zzz0010xxzxzx0x111x0xzzzxxxzxzzzxzxzxxxzzxzzzzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

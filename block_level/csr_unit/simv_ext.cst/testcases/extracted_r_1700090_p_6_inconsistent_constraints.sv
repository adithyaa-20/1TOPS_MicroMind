class c_1700090_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700090_6;
    c_1700090_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1111z011zxz000xz1z11x0z0zzx0x0x0xxzzxzxxxzzxxzzzxxxzzxzzxzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

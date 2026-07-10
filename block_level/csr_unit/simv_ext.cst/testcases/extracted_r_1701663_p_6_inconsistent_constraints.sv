class c_1701663_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701663_6;
    c_1701663_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzzzz1xxx1z00xz0x01x0010z10z10zxzxzxxxzzxxzzzxzxzzxzxzxzzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

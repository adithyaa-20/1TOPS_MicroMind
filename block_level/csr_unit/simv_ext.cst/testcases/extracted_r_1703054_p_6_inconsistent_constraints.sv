class c_1703054_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703054_6;
    c_1703054_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0110xz0x1110xx1011z0zzxx100zzxxzxzxxxxzxxxxzzxxzxxxzzzzxzzxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

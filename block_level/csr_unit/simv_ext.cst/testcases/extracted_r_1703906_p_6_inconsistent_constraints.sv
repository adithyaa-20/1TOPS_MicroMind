class c_1703906_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703906_6;
    c_1703906_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1001001x00x0zzx1zxxxz1xz1xxx0xzzzzxxxzzxzzzzzzzzzzxxzxzzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

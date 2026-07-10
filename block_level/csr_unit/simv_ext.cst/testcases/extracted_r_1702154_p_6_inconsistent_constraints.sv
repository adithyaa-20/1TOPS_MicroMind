class c_1702154_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702154_6;
    c_1702154_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1z11xx1111zzx011z0110z0z0z1zxx1xzzzxxxzxxxxxzzxxzzxxzzzzzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

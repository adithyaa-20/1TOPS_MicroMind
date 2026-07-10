class c_1704632_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704632_6;
    c_1704632_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzzx1011zzx0xx1z1x00x01z1010xx00xzxzzzxzzzzzxzzxzxxxzzzxxzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

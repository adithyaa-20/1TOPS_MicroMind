class c_1700861_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700861_6;
    c_1700861_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzxzxz1xzxzzxxx01x1zxz01xxxzx11xzxzxxxzzxxxzxzzzzzxzzxzzxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

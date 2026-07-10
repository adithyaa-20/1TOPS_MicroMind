class c_1703662_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703662_6;
    c_1703662_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzz1011zzzz10z0xx1111z0xz0z0zz0xxzzzzxxzxxxzzzxzzzxzxzzzxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

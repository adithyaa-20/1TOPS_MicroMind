class c_1703281_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703281_6;
    c_1703281_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xzxz0zxx1zx00xz10zzzxx00x1000zzxxzxxxzzxzzzzxxzzzzzxzzxxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

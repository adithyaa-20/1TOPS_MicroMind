class c_1703719_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703719_6;
    c_1703719_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz0110zxx01xx01x00xzxxx1z1x1xx1zxzzxzzzxzxzxxxxzzxzxxxzzzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

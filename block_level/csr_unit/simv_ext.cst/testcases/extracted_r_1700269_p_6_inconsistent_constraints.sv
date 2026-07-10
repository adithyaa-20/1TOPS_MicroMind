class c_1700269_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700269_6;
    c_1700269_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz10z1z0010z1101x101xxxx1xzxz00zxxzzzxxzzxxzzxzzxxxxzxxxxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

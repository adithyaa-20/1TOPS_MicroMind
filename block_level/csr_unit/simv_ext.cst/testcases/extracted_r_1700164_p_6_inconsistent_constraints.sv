class c_1700164_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700164_6;
    c_1700164_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0011x1x0011xz01zxx1xx10z01z01010xzzzzzzzzzxxxzzxzxzzzzzxzxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

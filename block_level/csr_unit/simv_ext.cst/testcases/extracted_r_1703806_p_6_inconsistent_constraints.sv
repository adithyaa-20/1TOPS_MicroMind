class c_1703806_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703806_6;
    c_1703806_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1x1001zxzz100100111x01xz0100z1zxzzxzxxxxxzxzxxxzxzzzzxzxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

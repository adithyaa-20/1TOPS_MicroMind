class c_1701822_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701822_6;
    c_1701822_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x01xz1zxxx10zz00z0zxxx1zzz101x1zxzxxzxzzzzxzzzxxxxzzxxxxxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

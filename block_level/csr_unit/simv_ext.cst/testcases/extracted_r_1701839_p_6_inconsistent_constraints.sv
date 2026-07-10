class c_1701839_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701839_6;
    c_1701839_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxx1zxzxxx1x0zxzxxxzz0x00xx0xz1xzzxzzzzzzxxxzzzzxxzxzxzxxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

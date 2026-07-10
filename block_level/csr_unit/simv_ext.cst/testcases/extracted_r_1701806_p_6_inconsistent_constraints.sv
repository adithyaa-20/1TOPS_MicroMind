class c_1701806_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701806_6;
    c_1701806_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxzxz0xzx0zxzzx11z1z1x1101z1xx10xzzxzxzxxzxzxxxxzzzzzzxxzxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

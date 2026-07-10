class c_1700549_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700549_6;
    c_1700549_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxx10zz1z11xzx1x01xxzxzzxxx00zxxxzxzxxzxxxzzxxxxxzxzxzzzzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

class c_38_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_38_5;
    c_38_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzxxzz00z00x011x1x010xx1z0x00xxxxxzzzzxxxzxzxxxxzzxzxxxxxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

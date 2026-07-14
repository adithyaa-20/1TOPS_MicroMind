class c_178_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_178_6;
    c_178_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz1zzz0z1z1z0z010xx1zxxx0xz00zxxxxxxxxzxzzzzxzzxzzxzxzzxxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
